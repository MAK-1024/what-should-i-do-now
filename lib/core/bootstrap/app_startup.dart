import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wsidappp/core/config/app_config.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/notifications/fcm_service.dart';
import 'package:wsidappp/core/notifications/task_reminder_service.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/firebase_options.dart';

/// Cold-start timing for the brand splash shown before [MaterialApp.router].
abstract final class AppStartup {
  static DateTime? splashVisibleSince;

  /// Must match [AppSettingsCubit] storage key.
  static const String themePreferenceKey = 'app_theme_mode_name';

  /// Loaded in [main] before [runApp] so the boot splash matches saved theme.
  static ThemeMode initialThemeMode = ThemeMode.system;

  static ThemeMode readThemeMode(SharedPreferences prefs) {
    final String? themeName = prefs.getString(themePreferenceKey);
    return ThemeMode.values.firstWhere(
      (ThemeMode mode) => mode.name == themeName,
      orElse: () => ThemeMode.system,
    );
  }

  static bool resolvesToDark({
    required ThemeMode mode,
    required Brightness platformBrightness,
  }) {
    return switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
  }

  static Future<void> run() async {
    LicenseRegistry.addLicense(() async* {
      final String license =
          await rootBundle.loadString(AppAssets.tajawalOfl);
      yield LicenseEntryWithLineBreaks(<String>['Tajawal'], license);
    });

    tz.initializeTimeZones();
    try {
      final TimezoneInfo timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (e) {
      debugPrint('Could not set local timezone with name: $e');
      final Duration offset = DateTime.now().timeZoneOffset;
      for (final location in tz.timeZoneDatabase.locations.values) {
        if (location.currentTimeZone.offset == offset) {
          tz.setLocalLocation(location);
          break;
        }
      }
    }

    String supabaseUrl = AppConfig.supabaseUrl.trim();
    String supabaseAnonKey = AppConfig.supabaseAnonKey.trim();

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      try {
        await dotenv.load();
        if (supabaseUrl.isEmpty) {
          supabaseUrl = (dotenv.env['SUPABASE_URL'] ?? '').trim();
        }
        if (supabaseAnonKey.isEmpty) {
          supabaseAnonKey = (dotenv.env['SUPABASE_ANON_KEY'] ?? '').trim();
        }
      } catch (e) {
        debugPrint('AppStartup: could not load .env asset: $e');
      }
    }

    final bool hasValidSupabaseUrl =
        supabaseUrl.startsWith('https://') &&
        supabaseUrl.contains('.supabase.co');
    assert(
      hasValidSupabaseUrl && supabaseAnonKey.isNotEmpty,
      'SUPABASE_URL (https://*.supabase.co) and SUPABASE_ANON_KEY must be set via --dart-define or .env.',
    );
    if (!hasValidSupabaseUrl || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Invalid Supabase configuration: SUPABASE_URL must start with https:// and contain .supabase.co, and SUPABASE_ANON_KEY must be non-empty.',
      );
    }

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabaseAnonKey,
    );

    await configureDependencies();

    final NotificationService notificationService =
        getIt<NotificationService>();
    await notificationService.init();
    await getIt<TaskReminderService>().initialize();
    unawaited(getIt<FcmService>().initialize());
  }
}