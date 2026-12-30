import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/core/settings/reminder_preference.dart';

void main() {
  group('ReminderPreference', () {
    test('uses distinct fixed IDs 1001 and 1002 for daily and journal reminders', () {
      expect(NotificationService.dailyReminderId, 1001);
      expect(NotificationService.journalReminderId, 1002);
    });

    test('serializes and deserializes with hour/minute clamping', () {
      const ReminderPreference pref = ReminderPreference(
        enabled: true,
        hour: 21,
        minute: 30,
        customMessage: 'Write 2 lines tonight!',
      );

      final Map<String, dynamic> json = pref.toJson();
      final ReminderPreference restored = ReminderPreference.fromJson(json);
      expect(restored, equals(pref));

      final ReminderPreference clamped = ReminderPreference.fromJson(
        const <String, dynamic>{
          'enabled': true,
          'hour': 99,
          'minute': -5,
          'customMessage': 'Hi',
        },
      );
      expect(clamped.hour, 23);
      expect(clamped.minute, 0);
    });

    test('persists and loads preferences from SharedPreferences with defaults', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();

      final ReminderPreference initial = ReminderPreference.loadFromPrefs(
        prefs,
        'test_journal_pref',
        defaultHour: 21,
        defaultMinute: 0,
      );
      expect(initial.enabled, isFalse);
      expect(initial.hour, 21);
      expect(initial.minute, 0);
      expect(initial.customMessage, isEmpty);

      const ReminderPreference updated = ReminderPreference(
        enabled: true,
        hour: 20,
        minute: 15,
        customMessage: 'Time to reflect',
      );
      await updated.saveToPrefs(prefs, 'test_journal_pref');

      final ReminderPreference loaded = ReminderPreference.loadFromPrefs(
        prefs,
        'test_journal_pref',
        defaultHour: 21,
        defaultMinute: 0,
      );
      expect(loaded, equals(updated));
    });
  });
}
