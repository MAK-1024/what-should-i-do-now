import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/config/routes/app_router.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:wsidappp/firebase_options.dart';

/// Top-level background FCM handler invoked in its own isolate.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('FCM background init skipped: $e');
  }
}

/// Manages Firebase Cloud Messaging permissions, token syncing to Supabase
/// (`public.push_tokens`), foreground banners via `flutter_local_notifications`,
/// and notification tap handling.
@lazySingleton
class FcmService {
  FcmService(this._supabase, this._appUpdateRepository);

  final SupabaseClient _supabase;
  final AppUpdateRepository _appUpdateRepository;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<AuthState>? _authSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;

  static const String _channelId = 'wsid_push_updates';
  static const String _channelName = 'App Updates & Alerts';
  static const String _channelDescription =
      'Push notifications for app updates and reminders';

  String get _platformName {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  String _tokenPreview(String? token) {
    if (token == null || token.isEmpty) return 'null';
    final int len = token.length < 12 ? token.length : 12;
    return '${token.substring(0, len)}...';
  }

  /// Initializes FCM permissions, token syncing, foreground notifications, and
  /// tap handlers. Wrapped in `try/catch` so offline/debug/emulator failures
  /// never crash or block app startup.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final FirebaseMessaging messaging = FirebaseMessaging.instance;

      final NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM: permission status = ${settings.authorizationStatus}');

      await _initLocalNotifications();

      if (_supabase.auth.currentSession != null) {
        await syncCurrentToken(session: _supabase.auth.currentSession);
      } else {
        debugPrint(
          'FCM: auth check user_id = null (waiting for sign-in before syncing push_tokens)',
        );
      }

      // ignore: deprecated_member_use
      _tokenRefreshSub ??= messaging.onTokenRefresh.listen(
        (String token) {
          debugPrint('FCM: onTokenRefresh token = ${_tokenPreview(token)}');
          unawaited(_upsertToken(token, session: _supabase.auth.currentSession));
        },
        onError: (Object e) => debugPrint('FCM: onTokenRefresh error: $e'),
      );

      _authSub ??= _supabase.auth.onAuthStateChange.listen(
        (AuthState data) {
          final Session? session = data.session;
          if ((data.event == AuthChangeEvent.signedIn ||
                  data.event == AuthChangeEvent.initialSession ||
                  data.event == AuthChangeEvent.tokenRefreshed) &&
              session != null) {
            debugPrint(
              'FCM: auth event ${data.event.name}, syncing token for user_id = ${session.user.id}',
            );
            unawaited(syncCurrentToken(session: session));
          }
        },
        onError: (Object e) => debugPrint('FCM: auth listener error: $e'),
      );

      _foregroundSub ??= FirebaseMessaging.onMessage.listen(
        (RemoteMessage message) =>
            unawaited(_showForegroundNotification(message)),
        onError: (Object e) => debugPrint('FCM: onMessage error: $e'),
      );

      _openedAppSub ??= FirebaseMessaging.onMessageOpenedApp.listen(
        (RemoteMessage message) => unawaited(_handleNotificationTap(message)),
        onError: (Object e) => debugPrint('FCM: onMessageOpenedApp error: $e'),
      );

      final RemoteMessage? initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        unawaited(_handleNotificationTap(initialMessage));
      }
    } catch (e) {
      debugPrint('FCM: initialize skipped: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    if (kIsWeb) return;
    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings darwinSettings =
          DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _localNotifications.initialize(settings: settings);

      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    } catch (e) {
      debugPrint('FCM: _initLocalNotifications skipped: $e');
    }
  }

  /// Fetches the current device FCM token and upserts it to `public.push_tokens`
  /// when a valid authenticated [session] exists.
  Future<void> syncCurrentToken({Session? session}) async {
    try {
      final Session? activeSession = session ?? _supabase.auth.currentSession;
      debugPrint('FCM: auth check user_id = ${activeSession?.user.id ?? 'null'}');
      if (activeSession == null) {
        debugPrint('FCM: skipping push_tokens upsert — no active session');
        return;
      }

      // ignore: deprecated_member_use
      final String? token = await FirebaseMessaging.instance.getToken();
      debugPrint('FCM: getToken() returned ${_tokenPreview(token)}');
      if (token != null && token.isNotEmpty) {
        await _upsertToken(token, session: activeSession);
      }
    } catch (e) {
      debugPrint('FCM: syncCurrentToken failed: $e');
    }
  }

  Future<void> _upsertToken(String token, {Session? session}) async {
    final Session? activeSession = session ?? _supabase.auth.currentSession;
    if (activeSession == null) {
      debugPrint('FCM: skipping push_tokens upsert — user_id is null');
      return;
    }

    try {
      await _supabase.from(SupabaseTables.pushTokens).upsert(
        <String, dynamic>{
          'user_id': activeSession.user.id,
          'fcm_token': token,
          'platform': _platformName,
          'updated_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'fcm_token',
      );
      debugPrint(
        'FCM: push_tokens upsert succeeded for user_id=${activeSession.user.id} (${_tokenPreview(token)})',
      );
    } catch (e) {
      debugPrint('FCM: push_tokens upsert FAILED: $e');
    }
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (kIsWeb) return;
    try {
      final String? title =
          message.notification?.title ?? message.data['title'] as String?;
      final String? body =
          message.notification?.body ?? message.data['body'] as String?;
      if ((title == null || title.isEmpty) && (body == null || body.isEmpty)) {
        return;
      }

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      );
      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      final int id =
          (message.messageId ?? '${DateTime.now().millisecondsSinceEpoch}')
              .hashCode
              .abs();
      await _localNotifications.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('FCM: _showForegroundNotification skipped: $e');
    }
  }

  Future<void> _handleNotificationTap(RemoteMessage message) async {
    try {
      final AppUpdateCheckResult result =
          await _appUpdateRepository.checkForUpdate();
      if (result.isUpdateRequired) {
        appRouter.go(RouteList.forceUpdate, extra: result);
      }
    } catch (e) {
      debugPrint('FCM: _handleNotificationTap skipped: $e');
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _authSub?.cancel();
    await _foregroundSub?.cancel();
    await _openedAppSub?.cancel();
  }
}
