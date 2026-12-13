import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules and cancels local notifications for recurring tasks.
///
/// Guarded safely on [kIsWeb] so Web builds never invoke native-only APIs.
@lazySingleton
class TaskReminderService {
  TaskReminderService() : _plugin = FlutterLocalNotificationsPlugin();

  @visibleForTesting
  TaskReminderService.custom(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _channelId = 'wsid_recurring_tasks';
  static const String _channelName = 'Recurring Task Reminders';
  static const String _channelDescription =
      'Notifications when recurring tasks return to your pending list';

  static int notificationIdForTask(String taskId) =>
      1000 + (taskId.hashCode.abs() % 2000000000);

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    try {
      tz_data.initializeTimeZones();
    } catch (_) {}

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: initSettings);
      _initialized = true;
    } catch (e) {
      debugPrint('TaskReminderService: init skipped: $e');
    }
  }

  Future<void> scheduleRecurringTaskNotification({
    required String taskId,
    required String taskTitle,
    required DateTime scheduledAt,
    String? title,
    String? body,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) {
      await initialize();
    }
    if (!scheduledAt.isAfter(DateTime.now())) return;

    try {
      final tz.TZDateTime tzDate = tz.TZDateTime.from(scheduledAt, tz.local);
      await _plugin.zonedSchedule(
        id: notificationIdForTask(taskId),
        title: title ?? 'Task Ready Again',
        body: body ?? '"$taskTitle" is back in your pending tasks!',
        scheduledDate: tzDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('TaskReminderService: schedule error: $e');
    }
  }

  Future<void> cancelTaskNotification(String taskId) async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(id: notificationIdForTask(taskId));
    } catch (e) {
      debugPrint('TaskReminderService: cancel error: $e');
    }
  }
}
