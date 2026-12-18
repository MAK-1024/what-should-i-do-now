import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/suggestion/domain/usecases/get_random_suggestion_use_case.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/usecases/complete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/get_active_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/return_task_to_pool_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/take_task_use_case.dart';

@injectable
class SuggestionCubit extends Cubit<SuggestionState> {
  SuggestionCubit(
    this._getRandomSuggestionUseCase,
    this._getActiveTaskUseCase,
    this._takeTaskUseCase,
    this._completeTaskUseCase,
    this._returnTaskToPoolUseCase,
    this._notificationService,
  ) : super(const SuggestionState.initial());

  final GetRandomSuggestionUseCase _getRandomSuggestionUseCase;
  final GetActiveTaskUseCase _getActiveTaskUseCase;
  final TakeTaskUseCase _takeTaskUseCase;
  final CompleteTaskUseCase _completeTaskUseCase;
  final ReturnTaskToPoolUseCase _returnTaskToPoolUseCase;
  final NotificationService _notificationService;

  static const Duration _minDeciderAnimationDuration = AppMotion.cycleTotal;

  final List<String> _excludedIds = <String>[];
  String? _selectedCategoryId;
  List<Category> _categories = const <Category>[];

  String? get selectedCategoryId => _selectedCategoryId;
  List<Category> get categories => _categories;

  void setCategories(List<Category> categories) {
    _categories = List<Category>.unmodifiable(categories);
    emit(state.copyWith(categories: _categories));
  }

  /// Resets the decider back to its default "Can't decide?" ready state while
  /// preserving loaded categories and the active category filter.
  void resetToDefault() {
    _excludedIds.clear();
    emit(
      SuggestionState.initial(
        selectedCategoryId: _selectedCategoryId,
        categories: _categories,
      ),
    );
  }

  void selectCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    _excludedIds.clear();

    final Task? currentSuggested = state.mapOrNull(
      hasSuggestion: (s) => s.suggestedTask,
    );
    final bool isEmptyState = state.mapOrNull(
          empty: (_) => true,
          emptyForCategory: (_) => true,
        ) ??
        false;

    if (isEmptyState ||
        (currentSuggested != null &&
            categoryId != null &&
            currentSuggested.categoryId != categoryId)) {
      emit(
        SuggestionState.initial(
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      );
      return;
    }

    emit(state.copyWith(selectedCategoryId: _selectedCategoryId));
  }

  Future<void> checkActiveTask() async {
    final result = await _getActiveTaskUseCase();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        SuggestionState.error(
          message: failure.message,
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      ),
      (activeTask) {
        emit(
          SuggestionState.initial(
            selectedCategoryId: _selectedCategoryId,
            categories: _categories,
          ),
        );
      },
    );
  }

  Future<void> pickForMe({
    Duration minAnimationDuration = _minDeciderAnimationDuration,
  }) =>
      getRandomSuggestion(
        categoryId: _selectedCategoryId,
        minAnimationDuration: minAnimationDuration,
      );

  Future<void> pickAnother({
    Duration minAnimationDuration = _minDeciderAnimationDuration,
  }) =>
      getRandomSuggestion(
        categoryId: _selectedCategoryId,
        minAnimationDuration: minAnimationDuration,
      );

  Future<void> getRandomSuggestion({
    String? categoryId,
    Duration minAnimationDuration = _minDeciderAnimationDuration,
  }) async {
    final String? effectiveCategoryId = categoryId ?? _selectedCategoryId;
    emit(
      SuggestionState.suggesting(
        selectedCategoryId: _selectedCategoryId,
        categories: _categories,
      ),
    );
    final delayFuture = Future<void>.delayed(minAnimationDuration);
    final result = await _getRandomSuggestionUseCase(
      categoryId: effectiveCategoryId,
      excludeTaskIds: _excludedIds,
    );
    await delayFuture;
    if (isClosed) return;

    await result.fold(
      (failure) async {
        emit(
          SuggestionState.error(
            message: failure.message,
            selectedCategoryId: _selectedCategoryId,
            categories: _categories,
          ),
        );
      },
      (task) async {
        if (task != null &&
            task.nextDueAt != null &&
            task.nextDueAt!.isAfter(DateTime.now())) {
          _excludedIds.add(task.id);
          final retryResult = await _getRandomSuggestionUseCase(
            categoryId: effectiveCategoryId,
            excludeTaskIds: _excludedIds,
          );
          if (isClosed) return;
          retryResult.fold(
            (retryFailure) => emit(
              SuggestionState.error(
                message: retryFailure.message,
                selectedCategoryId: _selectedCategoryId,
                categories: _categories,
              ),
            ),
            (nextTask) {
              if (nextTask != null &&
                  (nextTask.nextDueAt == null ||
                      !nextTask.nextDueAt!.isAfter(DateTime.now()))) {
                _excludedIds.add(nextTask.id);
                emit(
                  SuggestionState.hasSuggestion(
                    suggestedTask: nextTask,
                    excludedIds: List<String>.unmodifiable(_excludedIds),
                    selectedCategoryId: _selectedCategoryId,
                    categories: _categories,
                  ),
                );
              } else {
                emit(
                  SuggestionState.empty(
                    message: 'No pending tasks found. Add tasks to get started!',
                    selectedCategoryId: _selectedCategoryId,
                    categories: _categories,
                  ),
                );
              }
            },
          );
          return;
        }
        if (task != null) {
          _excludedIds.add(task.id);
          emit(
            SuggestionState.hasSuggestion(
              suggestedTask: task,
              excludedIds: List<String>.unmodifiable(_excludedIds),
              selectedCategoryId: _selectedCategoryId,
              categories: _categories,
            ),
          );
          return;
        }

        if (_excludedIds.isNotEmpty) {
          _excludedIds.clear();
          final retryResult = await _getRandomSuggestionUseCase(
            categoryId: effectiveCategoryId,
            excludeTaskIds: _excludedIds,
          );
          if (isClosed) return;
          await retryResult.fold(
            (retryFailure) async => emit(
              SuggestionState.error(
                message: retryFailure.message,
                selectedCategoryId: _selectedCategoryId,
                categories: _categories,
              ),
            ),
            (retryTask) async {
              if (retryTask != null) {
                _excludedIds.add(retryTask.id);
                emit(
                  SuggestionState.hasSuggestion(
                    suggestedTask: retryTask,
                    excludedIds: List<String>.unmodifiable(_excludedIds),
                    selectedCategoryId: _selectedCategoryId,
                    categories: _categories,
                  ),
                );
              } else {
                await _emitEmptyForPool(effectiveCategoryId);
              }
            },
          );
          return;
        }

        await _emitEmptyForPool(effectiveCategoryId);
      },
    );
  }

  Future<void> _emitEmptyForPool(String? effectiveCategoryId) async {
    if (effectiveCategoryId == null) {
      emit(
        SuggestionState.empty(
          message: 'No pending tasks found. Add tasks to get started!',
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      );
      return;
    }

    // Check if the user has pending tasks in other categories.
    final overallResult = await _getRandomSuggestionUseCase(
      categoryId: null,
      excludeTaskIds: const <String>[],
    );
    if (isClosed) return;
    overallResult.fold(
      (failure) => emit(
        SuggestionState.emptyForCategory(
          categoryId: effectiveCategoryId,
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      ),
      (anyTask) {
        if (anyTask != null) {
          emit(
            SuggestionState.emptyForCategory(
              categoryId: effectiveCategoryId,
              selectedCategoryId: _selectedCategoryId,
              categories: _categories,
            ),
          );
        } else {
          emit(
            SuggestionState.empty(
              message: 'No pending tasks found. Add tasks to get started!',
              selectedCategoryId: _selectedCategoryId,
              categories: _categories,
            ),
          );
        }
      },
    );
  }

  Future<void> takeTask(String taskId) async {
    emit(
      SuggestionState.loading(
        selectedCategoryId: _selectedCategoryId,
        categories: _categories,
      ),
    );
    final result = await _takeTaskUseCase(taskId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        SuggestionState.error(
          message: failure.message,
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      ),
      (updatedTask) {
        _excludedIds.clear();
        emit(
          SuggestionState.initial(
            selectedCategoryId: _selectedCategoryId,
            categories: _categories,
          ),
        );
        if (updatedTask.estimatedDuration != null &&
            updatedTask.estimatedDuration! > 0) {
          _notificationService.scheduleTaskTimer(updatedTask);
        }
      },
    );
  }

  Future<void> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) async {
    emit(
      SuggestionState.loading(
        selectedCategoryId: _selectedCategoryId,
        categories: _categories,
      ),
    );
    final result = await _completeTaskUseCase(
      taskId,
      completedDurationSeconds: completedDurationSeconds,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        SuggestionState.error(
          message: failure.message,
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      ),
      (completedTask) {
        _excludedIds.clear();
        if (getIt.isRegistered<StreakStatsCubit>()) {
          final StreakStatsCubit streakCubit = getIt<StreakStatsCubit>();
          streakCubit.recordCompletionOptimistically(
            completedAt: completedTask.completedAt,
          );
          unawaited(streakCubit.loadStats());
        }
        emit(
          SuggestionState.initial(
            selectedCategoryId: _selectedCategoryId,
            categories: _categories,
          ),
        );
        _notificationService.cancelTaskTimer();
        _notificationService.showTaskCompletedCelebration(completedTask);
      },
    );
  }

  Future<void> returnToPool(String taskId) async {
    emit(
      SuggestionState.loading(
        selectedCategoryId: _selectedCategoryId,
        categories: _categories,
      ),
    );
    final result = await _returnTaskToPoolUseCase(taskId);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        SuggestionState.error(
          message: failure.message,
          selectedCategoryId: _selectedCategoryId,
          categories: _categories,
        ),
      ),
      (_) {
        _excludedIds.clear();
        emit(
          SuggestionState.initial(
            selectedCategoryId: _selectedCategoryId,
            categories: _categories,
          ),
        );
        _notificationService.cancelTaskTimer();
      },
    );
  }
}
