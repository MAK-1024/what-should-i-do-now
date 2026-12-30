import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:wsidappp/config/routes/app_router.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';
import 'package:wsidappp/features/tasks/presentation/task_flow_navigation.dart';

/// Central wrapper managing local push notifications and OS permissions:
/// - ID 0: Daily Reminder (recurring daily scheduled notification)
/// - ID 1: Task Timer (scheduled for the end of active task duration)
/// - ID 2: Task Completion (immediate celebration alert)
@lazySingleton
class NotificationService {
  NotificationService(this._prefs)
      : _plugin = FlutterLocalNotificationsPlugin();

  @visibleForTesting
  NotificationService.custom(this._prefs, this._plugin);

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;

  static const String _keyFirstLaunchPrompted =
      'has_prompted_notifications_first_launch';
  static const String _keyNotificationsEnabled =
      'app_notifications_enabled';

  static const int dailyReminderId = 1001;
  static const int journalReminderId = 1002;
  static const int taskTimerId = 1;
  static const int taskCompletedId = 2;

  static const String channelId = 'wsid_notifications';
  static const String channelName = "Da'oob Reminders";
  static const String channelDescription =
      'Notifications for daily reminders, active task timers, and celebrations';

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    channelId,
    channelName,
    channelDescription: channelDescription,
    importance: Importance.max,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
    showWhen: true,
    icon: '@mipmap/ic_launcher',
  );

  static const DarwinNotificationDetails _darwinDetails =
      DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidDetails,
    iOS: _darwinDetails,
  );

  /// Checks whether notifications are allowed to be scheduled and displayed.
  ///
  /// Returns `true` ONLY IF:
  /// 1. The user enabled notifications in the app settings (`_keyNotificationsEnabled`).
  /// 2. The operating system has granted notification permission.
  Future<bool> areNotificationsEnabled() async {
    final bool userEnabled =
        _prefs.getBool(_keyNotificationsEnabled) ?? false;
    if (!userEnabled) return false;
    return isPermissionGranted();
  }

  /// Checks whether notification permission is actively granted in the OS.
  Future<bool> isPermissionGranted() async {
    if (kIsWeb) return false;
    final PermissionStatus status = await Permission.notification.status;
    if (status.isGranted) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final bool canExact =
            await androidPlugin.canScheduleExactNotifications() ?? true;
        if (!canExact) {
          try {
            await androidPlugin.requestExactAlarmsPermission();
          } catch (_) {}
        }
      }
    }

    return status.isGranted;
  }

  /// Initializes the notification plugin settings.
  Future<void> init() async {
    if (kIsWeb || _isInitialized) return;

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

    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationResponse,
      );

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        const AndroidNotificationChannel channel = AndroidNotificationChannel(
          channelId,
          channelName,
          description: channelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        );
        await androidPlugin.createNotificationChannel(channel);
      }

      _isInitialized = true;
      await _handleInitialNotificationLaunch();
    } catch (e) {
      debugPrint('[NotificationService] init skipped: $e');
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    _handleNotificationPayload(response.payload);
  }

  /// Checks whether the app was cold-launched by tapping a local notification
  /// and navigates to the referenced destination if present.
  Future<void> _handleInitialNotificationLaunch() async {
    if (kIsWeb) return;
    try {
      final NotificationAppLaunchDetails? details =
          await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp == true) {
        final String? payload = details?.notificationResponse?.payload;
        if (payload != null && payload.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _handleNotificationPayload(payload);
          });
        }
      }
    } catch (e) {
      debugPrint('[NotificationService] launch details skipped: $e');
    }
  }

  Future<void> _handleNotificationPayload(String? payload) async {
    if (payload == null || payload.isEmpty) return;
    if (payload == 'route:journal') {
      unawaited(appRouter.push(RouteList.journal));
      return;
    }
    if (payload == 'route:home') {
      appRouter.go(RouteList.home);
      return;
    }
    await _openTaskFromPayload(payload);
  }

  Future<void> _openTaskFromPayload(String? payload) async {
    if (payload == null || !payload.startsWith('task_timer:')) return;
    final String taskId = payload.substring('task_timer:'.length).trim();
    if (taskId.isEmpty) return;

    try {
      if (!getIt.isRegistered<TaskRepository>()) return;
      final result = await getIt<TaskRepository>().getTasks();
      Task? target;
      result.fold((_) {}, (List<Task> tasks) {
        for (final Task t in tasks) {
          if (t.id == taskId) {
            target = t;
            break;
          }
        }
      });
      if (target == null) return;
      final BuildContext? navContext =
          AppRouter.rootNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        await TaskFlowNavigation.openTaskDetails(navContext, task: target!);
      }
    } catch (e) {
      debugPrint('[NotificationService] open task from payload skipped: $e');
    }
  }

  /// Whether the in-app first-launch notification explainer still needs to run.
  bool shouldPromptFirstLaunchPermission() {
    return !(_prefs.getBool(_keyFirstLaunchPrompted) ?? false);
  }

  /// Records the user's choice from [showNotificationPermissionDialog] and
  /// optionally requests OS permission when they tap allow.
  Future<void> completeFirstLaunchPermissionPrompt({
    required bool userWantsNotifications,
  }) async {
    await _prefs.setBool(_keyFirstLaunchPrompted, true);
    if (!userWantsNotifications) {
      await _prefs.setBool(_keyNotificationsEnabled, false);
      return;
    }
    final bool granted = await requestPermissions();
    await _prefs.setBool(_keyNotificationsEnabled, granted);
  }

  Future<bool> checkAndRequestFirstLaunchPermission() async {
    if (shouldPromptFirstLaunchPermission()) {
      await completeFirstLaunchPermissionPrompt(userWantsNotifications: true);
    }
    return areNotificationsEnabled();
  }

  /// Handles user-initiated permission toggle from the Settings/Profile screen.
  ///
  /// - If denied: prompts for permission.
  /// - If permanently denied (or denied again): routes user to the OS settings.
  /// - Returns `true` if permission is granted, otherwise `false`.
  Future<bool> requestPermissionOrOpenSettings() async {
    if (kIsWeb) return false;
    PermissionStatus status = await Permission.notification.status;

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      status = await Permission.notification.status;
      if (status.isGranted) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final bool canExact =
            await androidPlugin.canScheduleExactNotifications() ?? true;
        if (!canExact) {
          try {
            await androidPlugin.requestExactAlarmsPermission();
          } catch (_) {}
        }
      }
    }

    return status.isGranted;
    }

    if (status.isDenied) {
      status = await Permission.notification.request();
      if (status.isPermanentlyDenied || status.isDenied) {
        await openAppSettings();
        status = await Permission.notification.status;
      }
    }

    if (status.isGranted) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final bool canExact =
            await androidPlugin.canScheduleExactNotifications() ?? true;
        if (!canExact) {
          try {
            await androidPlugin.requestExactAlarmsPermission();
          } catch (_) {}
        }
      }
    }

    return status.isGranted;
  }

  /// Requests notification permissions on supported platforms.
  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    bool granted = true;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      final bool? notifGranted =
          await androidPlugin.requestNotificationsPermission();
      granted = notifGranted ?? false;
      try {
        await androidPlugin.requestExactAlarmsPermission();
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[NotificationService] requestExactAlarmsPermission: $e');
        }
      }
    }

    final iOSPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iOSPlugin != null) {
      final bool? iosGranted = await iOSPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = granted && (iosGranted ?? false);
    }

    return granted;
  }

  /// Schedules a zoned notification using [AndroidScheduleMode.exactAllowWhileIdle]
  /// when exact alarms are permitted, falling back to
  /// [AndroidScheduleMode.inexactAllowWhileIdle] otherwise.
  Future<void> _safeZonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final bool canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      final AndroidScheduleMode scheduleMode = canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      if (kDebugMode) {
        debugPrint(
          '[NotificationService] zonedSchedule id=$id at $scheduledDate (tz=${tz.local.name}, mode=$scheduleMode)',
        );
      }

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: _notificationDetails,
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    } catch (e) {
      debugPrint('[NotificationService] zonedSchedule error: $e');
    }
  }

  /// Schedules a recurring daily habit reminder (ID 1001) at [hour]:[minute].
  Future<void> scheduleDailyReminder({
    int hour = 9,
    int minute = 0,
    String? title,
    String? customBody,
  }) async {
    if (kIsWeb) return;
    if (!await isPermissionGranted()) {
      await cancelDailyReminder();
      return;
    }

    await init();
    final tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);
    final String body = (customBody != null && customBody.trim().isNotEmpty)
        ? customBody.trim()
        : 'Time to check off your daily habits!';

    await _safeZonedSchedule(
      id: dailyReminderId,
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : 'Daily Habit Reminder',
      body: body,
      scheduledDate: scheduledDate,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'route:home',
    );
  }

  /// Schedules a recurring daily journal reminder (ID 1002) at [hour]:[minute].
  Future<void> scheduleJournalReminder({
    int hour = 21,
    int minute = 0,
    String? title,
    String? customBody,
  }) async {
    if (kIsWeb) return;
    if (!await isPermissionGranted()) {
      await cancelJournalReminder();
      return;
    }

    await init();
    final tz.TZDateTime scheduledDate = _nextInstanceOfTime(hour, minute);
    final String body = (customBody != null && customBody.trim().isNotEmpty)
        ? customBody.trim()
        : 'Take 2 minutes to reflect in your journal.';

    await _safeZonedSchedule(
      id: journalReminderId,
      title: (title != null && title.trim().isNotEmpty)
          ? title.trim()
          : 'Journal Reminder',
      body: body,
      scheduledDate: scheduledDate,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'route:journal',
    );
  }

  /// Schedules an alert when the [task]'s duration expires.
  /// (e.g. if estimatedDuration is 30, triggers 30 minutes from now).
  ///
  /// Does nothing if notifications are disabled or permission is missing.
  Future<void> scheduleTaskTimer(Task task) async {
    if (kIsWeb) return;
    if (!await areNotificationsEnabled()) return;

    final int? minutes = task.estimatedDuration;
    if (minutes == null || minutes <= 0) return;

    await init();
    final tz.TZDateTime scheduledDate =
        tz.TZDateTime.now(tz.local).add(Duration(minutes: minutes));

    await _safeZonedSchedule(
      id: taskTimerId,
      title: 'Timer Complete!',
      body:
          "Your timer for ${task.title} finished. Tap to review and mark it done!",
      scheduledDate: scheduledDate,
      payload: 'task_timer:${task.id}',
    );
  }

  /// Displays an immediate test notification so the user can verify permissions
  /// and notification channel delivery.
  Future<void> showTestNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;
    if (!await isPermissionGranted()) return;
    await init();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _notificationDetails,
      payload: payload,
    );
  }

  /// Displays an immediate congratulatory notification upon task completion.
  ///
  /// Does nothing if notifications are disabled or permission is missing.
  Future<void> showTaskCompletedCelebration(Task task) async {
    if (kIsWeb) return;
    if (!await areNotificationsEnabled()) return;

    await init();
    await _plugin.show(
      id: taskCompletedId,
      title: 'Task Completed!',
      body: 'Great job completing ${task.title}!',
      notificationDetails: _notificationDetails,
    );
  }

  /// Cancels the scheduled task timer notification (ID 1).
  Future<void> cancelTaskTimer() async {
    if (kIsWeb) return;
    await _plugin.cancel(id: taskTimerId);
  }

  /// Cancels the recurring daily reminder notification (ID 1001).
  Future<void> cancelDailyReminder() async {
    if (kIsWeb) return;
    await _plugin.cancel(id: dailyReminderId);
  }

  /// Cancels the recurring journal reminder notification (ID 1002).
  Future<void> cancelJournalReminder() async {
    if (kIsWeb) return;
    await _plugin.cancel(id: journalReminderId);
  }

  /// Cancels all notifications across all IDs.
  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  /// Computes the next [tz.TZDateTime] for a given [hour] and [minute] using
  /// the device's true local wall-clock [DateTime.now()].
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final DateTime now = DateTime.now();
    DateTime localTarget = DateTime(
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!localTarget.isAfter(now)) {
      localTarget = localTarget.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(localTarget, tz.local);
  }
}
