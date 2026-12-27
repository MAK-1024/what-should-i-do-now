import 'dart:async';

import 'package:fpdart/fpdart.dart' hide Task;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/core/notifications/task_reminder_service.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';

/// Supabase-backed implementation of [TaskRepository].
@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl(this._supabase, this._taskReminderService);

  final SupabaseClient _supabase;
  final TaskReminderService _taskReminderService;

  /// Computes the next due timestamp for a recurring task, clamping monthly
  /// dates to the last valid day of the target month.
  ///
  /// When [anchor] is provided, the resulting local hour and minute from
  /// [anchor] are preserved on the next occurrence.
  static DateTime computeNextDueAt(
    DateTime from,
    RepeatInterval interval, {
    DateTime? anchor,
  }) {
    if (interval == RepeatInterval.none) return from.toUtc();
    if (anchor == null) {
      final DateTime utc = from.toUtc();
      return switch (interval) {
        RepeatInterval.none => utc,
        RepeatInterval.daily => utc.add(const Duration(days: 1)),
        RepeatInterval.weekly => utc.add(const Duration(days: 7)),
        RepeatInterval.monthly => _addOneMonthClamped(utc),
      };
    }

    final DateTime anchorLocal = anchor.toLocal();
    final DateTime fromLocal = from.toLocal();
    DateTime candidateLocal = _stepLocal(
      anchorLocal.isAfter(fromLocal) ? anchorLocal : fromLocal,
      interval,
      anchorLocal.hour,
      anchorLocal.minute,
    );
    while (!candidateLocal.isAfter(fromLocal)) {
      candidateLocal = _stepLocal(
        candidateLocal,
        interval,
        anchorLocal.hour,
        anchorLocal.minute,
      );
    }
    return candidateLocal.toUtc();
  }

  static DateTime _stepLocal(
    DateTime baseLocal,
    RepeatInterval interval,
    int hour,
    int minute,
  ) {
    return switch (interval) {
      RepeatInterval.none => baseLocal,
      RepeatInterval.daily => DateTime(
          baseLocal.year,
          baseLocal.month,
          baseLocal.day + 1,
          hour,
          minute,
        ),
      RepeatInterval.weekly => DateTime(
          baseLocal.year,
          baseLocal.month,
          baseLocal.day + 7,
          hour,
          minute,
        ),
      RepeatInterval.monthly => () {
          final int nextYear =
              baseLocal.month == 12 ? baseLocal.year + 1 : baseLocal.year;
          final int nextMonth = baseLocal.month == 12 ? 1 : baseLocal.month + 1;
          final int maxDay = DateTime(nextYear, nextMonth + 1, 0).day;
          final int clampedDay = baseLocal.day > maxDay ? maxDay : baseLocal.day;
          return DateTime(nextYear, nextMonth, clampedDay, hour, minute);
        }(),
    };
  }

  static DateTime _addOneMonthClamped(DateTime utc) {
    final int nextYear = utc.month == 12 ? utc.year + 1 : utc.year;
    final int nextMonth = utc.month == 12 ? 1 : utc.month + 1;
    final int maxDay = DateTime.utc(nextYear, nextMonth + 1, 0).day;
    final int clampedDay = utc.day > maxDay ? maxDay : utc.day;
    return DateTime.utc(
      nextYear,
      nextMonth,
      clampedDay,
      utc.hour,
      utc.minute,
      utc.second,
      utc.millisecond,
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Converts [TaskStatus.inProgress] to its DB string `'in_progress'`;
  /// all other statuses use their [Enum.name].
  String _statusToDb(TaskStatus status) =>
      status == TaskStatus.inProgress ? 'in_progress' : status.name;

  // ── TaskRepository ────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async {
    try {
      var query = _supabase.from(SupabaseTables.tasks).select();
      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }
      if (status != null) {
        query = query.eq('status', _statusToDb(status));
      }
      final data = await query.order('created_at', ascending: false);
      final tasks = (data as List<dynamic>)
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
      return right(tasks);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Task>> createTask({
    required String categoryId,
    required String title,
    String? description,
    TaskPriority priority = TaskPriority.medium,
    int? estimatedDuration,
    String? link,
    RepeatInterval repeatInterval = RepeatInterval.none,
    DateTime? nextDueAt,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        return left(const AuthFailure(message: 'User not authenticated'));
      }
      final DateTime? persistedNextDueAt =
          repeatInterval == RepeatInterval.none ? null : nextDueAt?.toUtc();
      final data = await _supabase
          .from(SupabaseTables.tasks)
          .insert({
            'user_id': currentUser.id,
            'category_id': categoryId,
            'title': title,
            'description': description,
            'priority': priority.name,
            'estimated_duration': estimatedDuration,
            'link': link,
            'repeat_interval': repeatInterval.name,
            if (persistedNextDueAt != null)
              'next_due_at': persistedNextDueAt.toIso8601String(),
            'status': 'pending',
          })
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Failed to create task.'));
      }
      final Task createdTask = Task.fromJson(data);
      if (createdTask.repeatInterval != RepeatInterval.none &&
          createdTask.nextDueAt != null &&
          createdTask.nextDueAt!.isAfter(DateTime.now())) {
        unawaited(
          _taskReminderService.scheduleRecurringTaskNotification(
            taskId: createdTask.id,
            taskTitle: createdTask.title,
            scheduledAt: createdTask.nextDueAt!.toLocal(),
          ),
        );
      }
      return right(createdTask);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Task>> updateTask(Task task) async {
    try {
      final data = await _supabase
          .from(SupabaseTables.tasks)
          .update(task.toJson())
          .eq('id', task.id)
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Task not found.'));
      }
      final Task updatedTask = Task.fromJson(data);
      if (updatedTask.repeatInterval == RepeatInterval.none ||
          updatedTask.nextDueAt == null ||
          !updatedTask.nextDueAt!.isAfter(DateTime.now())) {
        unawaited(_taskReminderService.cancelTaskNotification(updatedTask.id));
      } else {
        unawaited(
          _taskReminderService.scheduleRecurringTaskNotification(
            taskId: updatedTask.id,
            taskTitle: updatedTask.title,
            scheduledAt: updatedTask.nextDueAt!.toLocal(),
          ),
        );
      }
      return right(updatedTask);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String taskId) async {
    try {
      await _supabase
          .from(SupabaseTables.tasks)
          .delete()
          .eq('id', taskId);
      unawaited(_taskReminderService.cancelTaskNotification(taskId));
      return right(null);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Task?>> getActiveTask() async {
    try {
      final data = await _supabase
          .from(SupabaseTables.tasks)
          .select()
          .eq('status', 'in_progress')
          .maybeSingle();
      return right(data != null ? Task.fromJson(data) : null);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Task>> takeTask(String taskId) async {
    try {
      final data = await _supabase
          .from(SupabaseTables.tasks)
          .update({'status': 'in_progress'})
          .eq('id', taskId)
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Task not found.'));
      }
      return right(Task.fromJson(data));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Task>> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) async {
    try {
      final Map<String, dynamic> payload = <String, dynamic>{
        'status': 'completed',
        'completed_at': DateTime.now().toUtc().toIso8601String(),
        'completed_duration_seconds': ?completedDurationSeconds,
      };
      final data = await _supabase
          .from(SupabaseTables.tasks)
          .update(payload)
          .eq('id', taskId)
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Task not found.'));
      }
      final Task completedTask = Task.fromJson(data);

      if (completedTask.repeatInterval != RepeatInterval.none) {
        final DateTime nextDueAt = computeNextDueAt(
          DateTime.now().toUtc(),
          completedTask.repeatInterval,
          anchor: completedTask.nextDueAt,
        );
        final nextData = await _supabase
            .from(SupabaseTables.tasks)
            .insert(<String, dynamic>{
              'user_id': completedTask.userId,
              'category_id': completedTask.categoryId,
              'title': completedTask.title,
              'description': completedTask.description,
              'priority': completedTask.priority.name,
              'estimated_duration': completedTask.estimatedDuration,
              'link': completedTask.link,
              'repeat_interval': completedTask.repeatInterval.name,
              'next_due_at': nextDueAt.toIso8601String(),
              'status': 'pending',
            })
            .select()
            .maybeSingle();
        if (nextData != null) {
          final Task nextTask = Task.fromJson(nextData);
          unawaited(
            _taskReminderService.scheduleRecurringTaskNotification(
              taskId: nextTask.id,
              taskTitle: nextTask.title,
              scheduledAt: nextDueAt.toLocal(),
            ),
          );
        }
      }

      return right(completedTask);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Task>> returnToPool(String taskId) async {
    try {
      final data = await _supabase
          .from(SupabaseTables.tasks)
          .update({'status': 'pending', 'completed_at': null})
          .eq('id', taskId)
          .select()
          .maybeSingle();
      if (data == null) {
        return left(const ServerFailure(message: 'Task not found.'));
      }
      return right(Task.fromJson(data));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }
}
