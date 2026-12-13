import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/focus/data/focus_session_store.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';

/// Aggregated consistency streak and weekly productivity statistics.
class StreakStats extends Equatable {
  const StreakStats({
    required this.activeDates,
    required this.currentStreak,
    required this.longestStreak,
    required this.currentWeekActiveDays,
    required this.tasksCompletedThisWeek,
    required this.tasksCompletedLastWeek,
    required this.focusMinutesThisWeek,
    required this.focusMinutesLastWeek,
    required this.mostProductiveCategory,
    required this.mostProductiveCategoryCount,
    required this.averageEstimatedMinutes,
    required this.averageActualMinutes,
    required this.completedTasksByDay,
    required this.focusSessionsByDay,
  });

  static const StreakStats empty = StreakStats(
    activeDates: <DateTime>{},
    currentStreak: 0,
    longestStreak: 0,
    currentWeekActiveDays: <bool>[
      false,
      false,
      false,
      false,
      false,
      false,
      false,
    ],
    tasksCompletedThisWeek: 0,
    tasksCompletedLastWeek: 0,
    focusMinutesThisWeek: 0,
    focusMinutesLastWeek: 0,
    mostProductiveCategory: null,
    mostProductiveCategoryCount: 0,
    averageEstimatedMinutes: null,
    averageActualMinutes: null,
    completedTasksByDay: <DateTime, List<Task>>{},
    focusSessionsByDay: <DateTime, List<FocusSessionRecord>>{},
  );

  final Set<DateTime> activeDates;
  final int currentStreak;
  final int longestStreak;
  final List<bool> currentWeekActiveDays;
  final int tasksCompletedThisWeek;
  final int tasksCompletedLastWeek;
  final int focusMinutesThisWeek;
  final int focusMinutesLastWeek;
  final Category? mostProductiveCategory;
  final int mostProductiveCategoryCount;
  final double? averageEstimatedMinutes;
  final double? averageActualMinutes;
  final Map<DateTime, List<Task>> completedTasksByDay;
  final Map<DateTime, List<FocusSessionRecord>> focusSessionsByDay;

  @override
  List<Object?> get props => <Object?>[
        activeDates,
        currentStreak,
        longestStreak,
        currentWeekActiveDays,
        tasksCompletedThisWeek,
        tasksCompletedLastWeek,
        focusMinutesThisWeek,
        focusMinutesLastWeek,
        mostProductiveCategory,
        mostProductiveCategoryCount,
        averageEstimatedMinutes,
        averageActualMinutes,
        completedTasksByDay,
        focusSessionsByDay,
      ];
}
