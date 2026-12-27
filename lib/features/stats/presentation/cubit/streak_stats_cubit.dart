import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/focus/data/focus_session_store.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';
import 'package:wsidappp/features/stats/domain/usecases/calculate_streak_and_stats_use_case.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';

@lazySingleton
class StreakStatsCubit extends Cubit<StreakStatsState> {
  StreakStatsCubit(
    this._taskRepository,
    this._categoryRepository,
    this._focusSessionStore,
    this._calculateStreakAndStatsUseCase,
  ) : super(const StreakStatsInitial());

  final TaskRepository _taskRepository;
  final CategoryRepository _categoryRepository;
  final FocusSessionStore _focusSessionStore;
  final CalculateStreakAndStatsUseCase _calculateStreakAndStatsUseCase;

  Future<void> loadStats({DateTime? now}) async {
    if (state is! StreakStatsLoaded) {
      emit(const StreakStatsLoading());
    }

    final Either<Failure, List<Task>> tasksResult =
        await _taskRepository.getTasks(status: TaskStatus.completed);
    final Either<Failure, List<Category>> categoriesResult =
        await _categoryRepository.getCategories();
    final List<FocusSessionRecord> sessions =
        await _focusSessionStore.getSessions();

    if (isClosed) return;

    tasksResult.fold(
      (Failure failure) => emit(StreakStatsError(failure.message)),
      (List<Task> tasks) {
        final List<Category> categories = categoriesResult.getOrElse(
          (_) => const <Category>[],
        );
        final StreakStats stats = _calculateStreakAndStatsUseCase(
          tasks: tasks,
          focusSessions: sessions,
          categories: categories,
          now: now,
        );
        emit(StreakStatsLoaded(stats));
      },
    );
  }

  /// Optimistically marks [completedAt] (defaulting to today) as active so
  /// the AppBar and Streak views reflect progress immediately before [loadStats]
  /// finishes reconciling with Supabase and local storage.
  void recordCompletionOptimistically({DateTime? completedAt}) {
    if (isClosed) return;
    final StreakStatsState current = state;
    if (current is! StreakStatsLoaded) return;

    final DateTime local = (completedAt ?? DateTime.now()).toLocal();
    final DateTime day = DateTime(local.year, local.month, local.day);
    final StreakStats stats = current.stats;
    if (stats.activeDates.contains(day)) return;

    final Set<DateTime> updatedDates = <DateTime>{...stats.activeDates, day};
    final int newStreak = stats.currentStreak + 1;
    final int newLongest =
        newStreak > stats.longestStreak ? newStreak : stats.longestStreak;

    final List<bool> updatedWeek = List<bool>.from(stats.currentWeekActiveDays);
    final int weekdayIndex = day.weekday - 1;
    if (weekdayIndex >= 0 && weekdayIndex < updatedWeek.length) {
      updatedWeek[weekdayIndex] = true;
    }

    emit(
      StreakStatsLoaded(
        StreakStats(
          currentStreak: newStreak,
          longestStreak: newLongest,
          activeDates: updatedDates,
          currentWeekActiveDays: updatedWeek,
          tasksCompletedThisWeek: stats.tasksCompletedThisWeek,
          tasksCompletedLastWeek: stats.tasksCompletedLastWeek,
          focusMinutesThisWeek: stats.focusMinutesThisWeek,
          focusMinutesLastWeek: stats.focusMinutesLastWeek,
          mostProductiveCategory: stats.mostProductiveCategory,
          mostProductiveCategoryCount: stats.mostProductiveCategoryCount,
          averageEstimatedMinutes: stats.averageEstimatedMinutes,
          averageActualMinutes: stats.averageActualMinutes,
          completedTasksByDay: stats.completedTasksByDay,
          focusSessionsByDay: stats.focusSessionsByDay,
        ),
      ),
    );
  }
}
