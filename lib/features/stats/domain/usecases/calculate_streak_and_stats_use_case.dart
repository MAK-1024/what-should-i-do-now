import 'package:injectable/injectable.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/focus/data/focus_session_store.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';

/// Pure domain calculator for daily consistency streaks and weekly stats.
@injectable
class CalculateStreakAndStatsUseCase {
  const CalculateStreakAndStatsUseCase();

  static DateTime normalizeDay(DateTime dt) {
    final DateTime local = dt.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  StreakStats call({
    required List<Task> tasks,
    required List<FocusSessionRecord> focusSessions,
    required List<Category> categories,
    DateTime? now,
  }) {
    final DateTime today = normalizeDay(now ?? DateTime.now());
    final DateTime yesterday = today.subtract(const Duration(days: 1));
    final DateTime thisWeekStart =
        today.subtract(Duration(days: today.weekday - 1));
    final DateTime nextWeekStart = thisWeekStart.add(const Duration(days: 7));
    final DateTime lastWeekStart =
        thisWeekStart.subtract(const Duration(days: 7));

    final Set<DateTime> activeDates = <DateTime>{};
    final Map<DateTime, List<Task>> tasksByDay = <DateTime, List<Task>>{};
    final Map<DateTime, List<FocusSessionRecord>> sessionsByDay =
        <DateTime, List<FocusSessionRecord>>{};

    int tasksThisWeek = 0;
    int tasksLastWeek = 0;
    int secondsThisWeek = 0;
    int secondsLastWeek = 0;

    final Map<String, int> categoryCountsThisWeek = <String, int>{};
    double totalEstimatedMinutes = 0;
    double totalActualMinutes = 0;
    int timedTasksCount = 0;

    for (final Task task in tasks) {
      if (task.status != TaskStatus.completed || task.completedAt == null) {
        continue;
      }
      final DateTime day = normalizeDay(task.completedAt!);
      activeDates.add(day);
      tasksByDay.putIfAbsent(day, () => <Task>[]).add(task);

      final int taskSecs = task.completedDurationSeconds ?? 0;
      if (!day.isBefore(thisWeekStart) && day.isBefore(nextWeekStart)) {
        tasksThisWeek++;
        secondsThisWeek += taskSecs;
        final String? categoryId = task.categoryId;
        if (categoryId != null) {
          categoryCountsThisWeek[categoryId] =
              (categoryCountsThisWeek[categoryId] ?? 0) + 1;
        }
      } else if (!day.isBefore(lastWeekStart) && day.isBefore(thisWeekStart)) {
        tasksLastWeek++;
        secondsLastWeek += taskSecs;
      }

      if (task.estimatedDuration != null &&
          task.estimatedDuration! > 0 &&
          task.completedDurationSeconds != null &&
          task.completedDurationSeconds! > 0) {
        totalEstimatedMinutes += task.estimatedDuration!;
        totalActualMinutes += task.completedDurationSeconds! / 60.0;
        timedTasksCount++;
      }
    }

    for (final FocusSessionRecord session in focusSessions) {
      final DateTime day = normalizeDay(session.completedAt);
      activeDates.add(day);
      sessionsByDay.putIfAbsent(day, () => <FocusSessionRecord>[]).add(session);

      if (!day.isBefore(thisWeekStart) && day.isBefore(nextWeekStart)) {
        secondsThisWeek += session.durationSeconds;
      } else if (!day.isBefore(lastWeekStart) && day.isBefore(thisWeekStart)) {
        secondsLastWeek += session.durationSeconds;
      }
    }

    // Current streak: consecutive days ending today, or yesterday if today has
    // no activity yet.
    int currentStreak = 0;
    DateTime? cursor;
    if (activeDates.contains(today)) {
      cursor = today;
    } else if (activeDates.contains(yesterday)) {
      cursor = yesterday;
    }
    while (cursor != null && activeDates.contains(cursor)) {
      currentStreak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Longest streak across all active dates.
    int longestStreak = 0;
    if (activeDates.isNotEmpty) {
      final List<DateTime> sorted = activeDates.toList()..sort();
      int run = 1;
      longestStreak = 1;
      for (int i = 1; i < sorted.length; i++) {
        if (sorted[i].difference(sorted[i - 1]).inDays == 1) {
          run++;
          if (run > longestStreak) longestStreak = run;
        } else {
          run = 1;
        }
      }
    }

    // Current week Mo..Su active flags.
    final List<bool> currentWeekActiveDays = List<bool>.generate(
      7,
      (int i) => activeDates.contains(thisWeekStart.add(Duration(days: i))),
      growable: false,
    );

    // Most productive category this week.
    Category? topCategory;
    int topCategoryCount = 0;
    if (categoryCountsThisWeek.isNotEmpty) {
      String? topId;
      for (final MapEntry<String, int> entry in categoryCountsThisWeek.entries) {
        if (entry.value > topCategoryCount) {
          topCategoryCount = entry.value;
          topId = entry.key;
        }
      }
      if (topId != null) {
        for (final Category cat in categories) {
          if (cat.id == topId) {
            topCategory = cat;
            break;
          }
        }
      }
    }

    return StreakStats(
      activeDates: Set<DateTime>.unmodifiable(activeDates),
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      currentWeekActiveDays: currentWeekActiveDays,
      tasksCompletedThisWeek: tasksThisWeek,
      tasksCompletedLastWeek: tasksLastWeek,
      focusMinutesThisWeek: (secondsThisWeek / 60).round(),
      focusMinutesLastWeek: (secondsLastWeek / 60).round(),
      mostProductiveCategory: topCategory,
      mostProductiveCategoryCount: topCategoryCount,
      averageEstimatedMinutes: timedTasksCount > 0
          ? totalEstimatedMinutes / timedTasksCount
          : null,
      averageActualMinutes:
          timedTasksCount > 0 ? totalActualMinutes / timedTasksCount : null,
      completedTasksByDay: tasksByDay,
      focusSessionsByDay: sessionsByDay,
    );
  }
}
