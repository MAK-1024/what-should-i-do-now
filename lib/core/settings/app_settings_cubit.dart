import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/core/bootstrap/app_startup.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/core/settings/reminder_preference.dart';

class AppSettingsState extends Equatable {
  const AppSettingsState({
    required this.themeMode,
    required this.locale,
    required this.notificationsEnabled,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.dailyCustomMessage = '',
    this.journalReminderEnabled = false,
    this.journalReminderHour = 21,
    this.journalReminderMinute = 0,
    this.journalCustomMessage = '',
    this.avatarAsset = AppAssets.mascotGreen,
  });

  final ThemeMode themeMode;
  final Locale? locale;
  final bool notificationsEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String dailyCustomMessage;
  final bool journalReminderEnabled;
  final int journalReminderHour;
  final int journalReminderMinute;
  final String journalCustomMessage;
  final String avatarAsset;

  static const AppSettingsState defaults = AppSettingsState(
    themeMode: ThemeMode.system,
    locale: null,
    notificationsEnabled: false,
    reminderHour: 9,
    reminderMinute: 0,
    dailyCustomMessage: '',
    journalReminderEnabled: false,
    journalReminderHour: 21,
    journalReminderMinute: 0,
    journalCustomMessage: '',
    avatarAsset: AppAssets.mascotGreen,
  );

  AppSettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
    bool? notificationsEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? dailyCustomMessage,
    bool? journalReminderEnabled,
    int? journalReminderHour,
    int? journalReminderMinute,
    String? journalCustomMessage,
    String? avatarAsset,
  }) =>
      AppSettingsState(
        themeMode: themeMode ?? this.themeMode,
        locale: clearLocale ? null : (locale ?? this.locale),
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        dailyCustomMessage: dailyCustomMessage ?? this.dailyCustomMessage,
        journalReminderEnabled:
            journalReminderEnabled ?? this.journalReminderEnabled,
        journalReminderHour: journalReminderHour ?? this.journalReminderHour,
        journalReminderMinute:
            journalReminderMinute ?? this.journalReminderMinute,
        journalCustomMessage: journalCustomMessage ?? this.journalCustomMessage,
        avatarAsset: avatarAsset ?? this.avatarAsset,
      );

  @override
  List<Object?> get props => <Object?>[
        themeMode,
        locale,
        notificationsEnabled,
        reminderHour,
        reminderMinute,
        dailyCustomMessage,
        journalReminderEnabled,
        journalReminderHour,
        journalReminderMinute,
        journalCustomMessage,
        avatarAsset,
      ];
}

@lazySingleton
class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit(this._prefs, this._notificationService)
      : super(_initialState(_prefs));

  final SharedPreferences _prefs;
  final NotificationService _notificationService;

  static const String _keyTheme = AppStartup.themePreferenceKey;
  static const String _keyLanguage = 'app_language_code';
  static const String _keyNotifications = 'app_notifications_enabled';
  static const String _keyReminderHour = 'app_reminder_hour';
  static const String _keyReminderMinute = 'app_reminder_minute';
  static const String _keyDailyPref = 'app_daily_reminder_pref_v1';
  static const String _keyJournalPref = 'app_journal_reminder_pref_v1';
  static const String _keyAvatarAsset = 'app_avatar_asset';

  static bool _isValidAvatarValue(String? value) {
    if (value == null || value.isEmpty) return false;
    return AppAssets.avatarOptions.contains(value) ||
        value.startsWith('http://') ||
        value.startsWith('https://');
  }

  static AppSettingsState _initialState(SharedPreferences prefs) {
    final String? languageCode = prefs.getString(_keyLanguage);
    final String? storedAvatar = prefs.getString(_keyAvatarAsset);
    final ReminderPreference daily = ReminderPreference.loadFromPrefs(
      prefs,
      _keyDailyPref,
      defaultHour: 9,
      defaultMinute: 0,
      fallbackEnabled: prefs.getBool(_keyNotifications),
      fallbackHour: prefs.getInt(_keyReminderHour),
      fallbackMinute: prefs.getInt(_keyReminderMinute),
    );
    final ReminderPreference journal = ReminderPreference.loadFromPrefs(
      prefs,
      _keyJournalPref,
      defaultHour: 21,
      defaultMinute: 0,
    );

    return AppSettingsState.defaults.copyWith(
      themeMode: AppStartup.readThemeMode(prefs),
      locale: languageCode != null &&
              AppLocalizations.isSupported(languageCode)
          ? Locale(languageCode)
          : AppSettingsState.defaults.locale,
      notificationsEnabled: daily.enabled,
      reminderHour: daily.hour,
      reminderMinute: daily.minute,
      dailyCustomMessage: daily.customMessage,
      journalReminderEnabled: journal.enabled,
      journalReminderHour: journal.hour,
      journalReminderMinute: journal.minute,
      journalCustomMessage: journal.customMessage,
      avatarAsset: _isValidAvatarValue(storedAvatar)
          ? storedAvatar
          : AppSettingsState.defaults.avatarAsset,
    );
  }

  Future<void> loadSettings() async {
    await _notificationService.init();
    final String? themeName = _prefs.getString(_keyTheme);
    final String? languageCode = _prefs.getString(_keyLanguage);

    final bool osGranted = await _notificationService.isPermissionGranted();
    if (isClosed) return;

    final ReminderPreference daily = ReminderPreference.loadFromPrefs(
      _prefs,
      _keyDailyPref,
      defaultHour: 9,
      defaultMinute: 0,
      fallbackEnabled: _prefs.getBool(_keyNotifications),
      fallbackHour: _prefs.getInt(_keyReminderHour),
      fallbackMinute: _prefs.getInt(_keyReminderMinute),
    );
    final ReminderPreference journal = ReminderPreference.loadFromPrefs(
      _prefs,
      _keyJournalPref,
      defaultHour: 21,
      defaultMinute: 0,
    );

    final bool effectiveDaily = daily.enabled && osGranted;
    final bool effectiveJournal = journal.enabled && osGranted;

    if (daily.enabled != effectiveDaily) {
      await _persistDailyPref(daily.copyWith(enabled: effectiveDaily));
    }
    if (journal.enabled != effectiveJournal) {
      await _persistJournalPref(journal.copyWith(enabled: effectiveJournal));
    }
    if (isClosed) return;

    emit(
      AppSettingsState(
        themeMode: ThemeMode.values.firstWhere(
          (ThemeMode mode) => mode.name == themeName,
          orElse: () => AppSettingsState.defaults.themeMode,
        ),
        locale: languageCode != null &&
                AppLocalizations.isSupported(languageCode)
            ? Locale(languageCode)
            : AppSettingsState.defaults.locale,
        notificationsEnabled: effectiveDaily,
        reminderHour: daily.hour,
        reminderMinute: daily.minute,
        dailyCustomMessage: daily.customMessage,
        journalReminderEnabled: effectiveJournal,
        journalReminderHour: journal.hour,
        journalReminderMinute: journal.minute,
        journalCustomMessage: journal.customMessage,
        avatarAsset: state.avatarAsset,
      ),
    );

    await _rescheduleOrCancelDaily();
    await _rescheduleOrCancelJournal();
  }

  /// Synchronizes app notification toggle states with current OS permission.
  Future<void> syncWithSystemPermissions() async {
    final bool osGranted = await _notificationService.isPermissionGranted();
    if (isClosed) return;

    final ReminderPreference daily = ReminderPreference.loadFromPrefs(
      _prefs,
      _keyDailyPref,
      defaultHour: 9,
      defaultMinute: 0,
      fallbackEnabled: _prefs.getBool(_keyNotifications),
    );
    final ReminderPreference journal = ReminderPreference.loadFromPrefs(
      _prefs,
      _keyJournalPref,
      defaultHour: 21,
      defaultMinute: 0,
    );

    final bool effectiveDaily = daily.enabled && osGranted;
    final bool effectiveJournal = journal.enabled && osGranted;

    if (state.notificationsEnabled != effectiveDaily ||
        state.journalReminderEnabled != effectiveJournal) {
      emit(
        state.copyWith(
          notificationsEnabled: effectiveDaily,
          journalReminderEnabled: effectiveJournal,
        ),
      );
      await _persistDailyPref(daily.copyWith(enabled: effectiveDaily));
      await _persistJournalPref(journal.copyWith(enabled: effectiveJournal));
      await _rescheduleOrCancelDaily();
      await _rescheduleOrCancelJournal();
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setString(_keyTheme, mode.name);
  }

  Future<void> setLanguage(String? languageCode) async {
    if (languageCode == null || languageCode == 'system') {
      emit(state.copyWith(clearLocale: true));
      await _prefs.setString(_keyLanguage, 'system');
      return;
    }
    if (!AppLocalizations.isSupported(languageCode)) return;
    emit(state.copyWith(locale: Locale(languageCode)));
    await _prefs.setString(_keyLanguage, languageCode);
  }

  // ── Daily Habit Reminder (ID 1001) ─────────────────────────────────────────

  Future<void> updateReminderTime(int hour, int minute) async {
    emit(state.copyWith(reminderHour: hour, reminderMinute: minute));
    await _persistDailyPref(
      ReminderPreference(
        enabled: state.notificationsEnabled,
        hour: hour,
        minute: minute,
        customMessage: state.dailyCustomMessage,
      ),
    );
    await _rescheduleOrCancelDaily();
  }

  Future<void> updateDailyCustomMessage(String message) async {
    final String trimmed = message.trim();
    emit(state.copyWith(dailyCustomMessage: trimmed));
    await _persistDailyPref(
      ReminderPreference(
        enabled: state.notificationsEnabled,
        hour: state.reminderHour,
        minute: state.reminderMinute,
        customMessage: trimmed,
      ),
    );
    await _rescheduleOrCancelDaily();
  }

  Future<void> toggleNotifications(bool isEnabled) async {
    if (isEnabled) {
      final bool granted =
          await _notificationService.requestPermissionOrOpenSettings();
      if (isClosed) return;
      if (!granted) {
        emit(state.copyWith(notificationsEnabled: false));
        await _persistDailyPref(
          ReminderPreference(
            enabled: false,
            hour: state.reminderHour,
            minute: state.reminderMinute,
            customMessage: state.dailyCustomMessage,
          ),
        );
        await _notificationService.cancelDailyReminder();
        return;
      }
    }

    emit(state.copyWith(notificationsEnabled: isEnabled));
    await _persistDailyPref(
      ReminderPreference(
        enabled: isEnabled,
        hour: state.reminderHour,
        minute: state.reminderMinute,
        customMessage: state.dailyCustomMessage,
      ),
    );
    await _rescheduleOrCancelDaily();
  }

  /// Alias for [toggleNotifications].
  Future<void> setNotificationsEnabled(bool enabled) =>
      toggleNotifications(enabled);

  // ── Journal Reminder (ID 1002) ─────────────────────────────────────────────

  Future<void> updateJournalReminderTime(int hour, int minute) async {
    emit(
      state.copyWith(
        journalReminderHour: hour,
        journalReminderMinute: minute,
      ),
    );
    await _persistJournalPref(
      ReminderPreference(
        enabled: state.journalReminderEnabled,
        hour: hour,
        minute: minute,
        customMessage: state.journalCustomMessage,
      ),
    );
    await _rescheduleOrCancelJournal();
  }

  Future<void> updateJournalCustomMessage(String message) async {
    final String trimmed = message.trim();
    emit(state.copyWith(journalCustomMessage: trimmed));
    await _persistJournalPref(
      ReminderPreference(
        enabled: state.journalReminderEnabled,
        hour: state.journalReminderHour,
        minute: state.journalReminderMinute,
        customMessage: trimmed,
      ),
    );
    await _rescheduleOrCancelJournal();
  }

  Future<void> toggleJournalReminder(bool isEnabled) async {
    if (isEnabled) {
      final bool granted =
          await _notificationService.requestPermissionOrOpenSettings();
      if (isClosed) return;
      if (!granted) {
        emit(state.copyWith(journalReminderEnabled: false));
        await _persistJournalPref(
          ReminderPreference(
            enabled: false,
            hour: state.journalReminderHour,
            minute: state.journalReminderMinute,
            customMessage: state.journalCustomMessage,
          ),
        );
        await _notificationService.cancelJournalReminder();
        return;
      }
    }

    emit(state.copyWith(journalReminderEnabled: isEnabled));
    await _persistJournalPref(
      ReminderPreference(
        enabled: isEnabled,
        hour: state.journalReminderHour,
        minute: state.journalReminderMinute,
        customMessage: state.journalCustomMessage,
      ),
    );
    await _rescheduleOrCancelJournal();
  }

  Future<void> _persistDailyPref(ReminderPreference pref) async {
    await pref.saveToPrefs(_prefs, _keyDailyPref);
    await _prefs.setBool(_keyNotifications, pref.enabled);
    await _prefs.setInt(_keyReminderHour, pref.hour);
    await _prefs.setInt(_keyReminderMinute, pref.minute);
  }

  Future<void> _persistJournalPref(ReminderPreference pref) async {
    await pref.saveToPrefs(_prefs, _keyJournalPref);
  }

  Future<void> _rescheduleOrCancelDaily() async {
    if (state.notificationsEnabled) {
      await _notificationService.cancelDailyReminder();
      await _notificationService.scheduleDailyReminder(
        hour: state.reminderHour,
        minute: state.reminderMinute,
        customBody: state.dailyCustomMessage,
      );
    } else {
      await _notificationService.cancelDailyReminder();
    }
  }

  Future<void> _rescheduleOrCancelJournal() async {
    if (state.journalReminderEnabled) {
      await _notificationService.cancelJournalReminder();
      await _notificationService.scheduleJournalReminder(
        hour: state.journalReminderHour,
        minute: state.journalReminderMinute,
        customBody: state.journalCustomMessage,
      );
    } else {
      await _notificationService.cancelJournalReminder();
    }
  }

  Future<void> setAvatarAsset(String assetPath) async {
    if (!_isValidAvatarValue(assetPath)) return;
    emit(state.copyWith(avatarAsset: assetPath));
    await _prefs.setString(_keyAvatarAsset, assetPath);
  }
}
