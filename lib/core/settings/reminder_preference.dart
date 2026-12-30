import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local preference model for a customizable daily local notification.
class ReminderPreference extends Equatable {
  const ReminderPreference({
    this.enabled = false,
    this.hour = 9,
    this.minute = 0,
    this.customMessage = '',
  });

  final bool enabled;
  final int hour;
  final int minute;
  final String customMessage;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'enabled': enabled,
        'hour': hour,
        'minute': minute,
        'customMessage': customMessage,
      };

  factory ReminderPreference.fromJson(
    Map<String, dynamic> json, {
    int defaultHour = 9,
    int defaultMinute = 0,
  }) {
    final int rawHour = (json['hour'] as num?)?.toInt() ?? defaultHour;
    final int rawMinute = (json['minute'] as num?)?.toInt() ?? defaultMinute;
    return ReminderPreference(
      enabled: json['enabled'] == true,
      hour: rawHour.clamp(0, 23),
      minute: rawMinute.clamp(0, 59),
      customMessage: (json['customMessage'] as String?) ?? '',
    );
  }

  static ReminderPreference loadFromPrefs(
    SharedPreferences prefs,
    String storageKey, {
    int defaultHour = 9,
    int defaultMinute = 0,
    bool? fallbackEnabled,
    int? fallbackHour,
    int? fallbackMinute,
  }) {
    final String? raw = prefs.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return ReminderPreference.fromJson(
            decoded,
            defaultHour: defaultHour,
            defaultMinute: defaultMinute,
          );
        }
      } catch (_) {}
    }

    return ReminderPreference(
      enabled: fallbackEnabled ?? false,
      hour: (fallbackHour ?? defaultHour).clamp(0, 23),
      minute: (fallbackMinute ?? defaultMinute).clamp(0, 59),
      customMessage: '',
    );
  }

  Future<void> saveToPrefs(
    SharedPreferences prefs,
    String storageKey,
  ) async {
    await prefs.setString(storageKey, jsonEncode(toJson()));
  }

  ReminderPreference copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    String? customMessage,
  }) {
    return ReminderPreference(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      customMessage: customMessage ?? this.customMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[enabled, hour, minute, customMessage];
}
