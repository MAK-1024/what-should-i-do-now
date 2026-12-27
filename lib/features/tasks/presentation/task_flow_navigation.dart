import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/pages/add_task_page.dart';
import 'package:wsidappp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:wsidappp/features/tasks/presentation/pages/task_timer_page.dart';

/// Opens full-screen task flows with shell-scoped cubits.
abstract final class TaskFlowNavigation {
  static Future<bool?> openAddTask(
    BuildContext context, {
    String? initialCategoryId,
  }) {
    return Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<TaskListCubit>.value(
              value: context.read<TaskListCubit>(),
            ),
            BlocProvider<CategoryCubit>.value(
              value: context.read<CategoryCubit>(),
            ),
          ],
          child: AddTaskPage(initialCategoryId: initialCategoryId),
        ),
      ),
    );
  }

  static Future<void> openTaskDetails(
    BuildContext context, {
    required Task task,
  }) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<TaskListCubit>.value(
              value: context.read<TaskListCubit>(),
            ),
            BlocProvider<CategoryCubit>.value(
              value: context.read<CategoryCubit>(),
            ),
          ],
          child: TaskDetailsPage(task: task),
        ),
      ),
    );
  }

  static Future<bool?> openTaskTimer(
    BuildContext context, {
    required Task task,
  }) {
    return Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<TaskListCubit>.value(
              value: context.read<TaskListCubit>(),
            ),
            BlocProvider<CategoryCubit>.value(
              value: context.read<CategoryCubit>(),
            ),
          ],
          child: TaskTimerPage(task: task),
        ),
      ),
    );
  }
}
