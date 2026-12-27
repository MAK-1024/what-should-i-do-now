import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/update_category_use_case.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';
import 'package:wsidappp/features/tasks/domain/usecases/complete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/create_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/delete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/get_tasks_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/return_task_to_pool_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/take_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/update_task_use_case.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:wsidappp/features/tasks/presentation/pages/task_details_page.dart';
import 'package:wsidappp/features/tasks/presentation/pages/task_timer_page.dart';

class _FakeTaskRepository implements TaskRepository {
  _FakeTaskRepository(this.tasks);

  List<Task> tasks;
  int? lastCompletedDurationSeconds;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(tasks);

  @override
  Future<Either<Failure, Task>> createTask({
    String? categoryId,
    required String title,
    String? description,
    TaskPriority priority = TaskPriority.medium,
    int? estimatedDuration,
    String? link,
    RepeatInterval repeatInterval = RepeatInterval.none,
    DateTime? nextDueAt,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Task>> updateTask(Task task) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deleteTask(String taskId) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Task?>> getActiveTask() async => right(null);

  @override
  Future<Either<Failure, Task>> takeTask(String taskId) async {
    final Task updated =
        tasks.first.copyWith(status: TaskStatus.inProgress);
    tasks = <Task>[updated];
    return right(updated);
  }

  @override
  Future<Either<Failure, Task>> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) async {
    lastCompletedDurationSeconds = completedDurationSeconds;
    final Task updated = tasks.first.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.utc(2026, 12, 13, 12),
      completedDurationSeconds: completedDurationSeconds,
    );
    tasks = <Task>[updated];
    return right(updated);
  }

  @override
  Future<Either<Failure, Task>> returnToPool(String taskId) async =>
      right(tasks.first.copyWith(status: TaskStatus.pending));
}

class _FakeCategoryRepository implements CategoryRepository {
  @override
  Future<Either<Failure, List<Category>>> getCategories() async =>
      right(const <Category>[]);

  @override
  Future<Either<Failure, Category>> createCategory({
    required String name,
    String? color,
    String? icon,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, List<Category>>> restoreDefaultCategories() =>
      throw UnimplementedError();
}

class _FakeNotificationService extends Fake implements NotificationService {
  @override
  Future<void> scheduleTaskTimer(Task task, {int? durationMinutes}) async {}

  @override
  Future<void> cancelTaskTimer() async {}

  @override
  Future<void> showTaskCompletedCelebration(Task task) async {}
}

void main() {
  final DateTime now = DateTime.utc(2026, 12, 13, 12);
  final Task sampleTask = Task(
    id: 'task-1',
    userId: 'user-1',
    categoryId: 'cat-1',
    title: 'water the plants',
    estimatedDuration: 45,
    status: TaskStatus.pending,
    createdAt: now,
    updatedAt: now,
  );

  TaskListCubit buildTaskCubit(_FakeTaskRepository repo) => TaskListCubit(
        GetTasksUseCase(repo),
        CreateTaskUseCase(repo),
        UpdateTaskUseCase(repo),
        DeleteTaskUseCase(repo),
        TakeTaskUseCase(repo),
        CompleteTaskUseCase(repo),
        ReturnTaskToPoolUseCase(repo),
        _FakeNotificationService(),
      );

  CategoryCubit buildCategoryCubit() {
    final _FakeCategoryRepository repo = _FakeCategoryRepository();
    return CategoryCubit(
      GetCategoriesUseCase(repo),
      CreateCategoryUseCase(repo),
      DeleteCategoryUseCase(repo),
      UpdateCategoryUseCase(repo),
    );
  }

  Widget wrap(Widget child, TaskListCubit taskCubit, CategoryCubit catCubit) {
    return MaterialApp(
      theme: buildLightTheme(),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<TaskListCubit>.value(value: taskCubit),
          BlocProvider<CategoryCubit>.value(value: catCubit),
        ],
        child: child,
      ),
    );
  }

  testWidgets(
    'TaskTimerPage pre-populates from estimatedDuration, allows preset change, and completes early with elapsed seconds',
    (WidgetTester tester) async {
      final _FakeTaskRepository repo = _FakeTaskRepository(<Task>[sampleTask]);
      final TaskListCubit taskCubit = buildTaskCubit(repo);
      final CategoryCubit catCubit = buildCategoryCubit();

      await taskCubit.loadTasks();
      await tester.pumpWidget(
        wrap(
          TaskTimerPage(
            task: sampleTask,
            tickDuration: const Duration(milliseconds: 50),
          ),
          taskCubit,
          catCubit,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('set timer'), findsOneWidget);
      expect(find.text('water the plants'), findsOneWidget);
      expect(find.text('00:45:00'), findsOneWidget);
      expect(find.text('00:30:00'), findsOneWidget);
      expect(find.text('00:25:00'), findsOneWidget);

      await tester.tap(find.text('00:25:00'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('task-timer-primary-btn')),
      );
      await tester.pump(const Duration(milliseconds: 130));

      expect(find.text('timer'), findsOneWidget);
      expect(find.text('task done'), findsOneWidget);
      expect(find.text('exit task'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('task-timer-primary-btn')),
      );
      await tester.pumpAndSettle();

      expect(repo.lastCompletedDurationSeconds, isNotNull);
      expect(repo.lastCompletedDurationSeconds, greaterThanOrEqualTo(1));

      await taskCubit.close();
      await catCubit.close();
    },
  );

  testWidgets(
    'TaskDetailsPage displays completed on and completed in for completed tasks with duration',
    (WidgetTester tester) async {
      final Task completedTask = sampleTask.copyWith(
        status: TaskStatus.completed,
        completedAt: now,
        completedDurationSeconds: 25 * 60,
      );
      final _FakeTaskRepository repo =
          _FakeTaskRepository(<Task>[completedTask]);
      final TaskListCubit taskCubit = buildTaskCubit(repo);
      final CategoryCubit catCubit = buildCategoryCubit();

      await taskCubit.loadTasks();
      await tester.pumpWidget(
        wrap(TaskDetailsPage(task: completedTask), taskCubit, catCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('completed on'), findsOneWidget);
      expect(find.text('completed in'), findsOneWidget);
      expect(find.text('25 minutes'), findsOneWidget);
      expect(find.text('edit task'), findsNothing);
      expect(find.text('start timer'), findsNothing);
      expect(find.text('mark done'), findsNothing);
      expect(find.text('delete task'), findsOneWidget);

      await taskCubit.close();
      await catCubit.close();
    },
  );

  testWidgets(
    'EditTaskPage hides save changes and keeps delete task when task is completed',
    (WidgetTester tester) async {
      final Task completedTask = sampleTask.copyWith(
        status: TaskStatus.completed,
        completedAt: now,
      );
      final _FakeTaskRepository repo =
          _FakeTaskRepository(<Task>[completedTask]);
      final TaskListCubit taskCubit = buildTaskCubit(repo);
      final CategoryCubit catCubit = buildCategoryCubit();

      await taskCubit.loadTasks();
      await tester.pumpWidget(
        wrap(EditTaskPage(task: completedTask), taskCubit, catCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('save changes'), findsNothing);
      expect(find.text('delete task'), findsOneWidget);

      await taskCubit.close();
      await catCubit.close();
    },
  );

  testWidgets(
    'TaskTimerPage supports tap-to-type duration input (01:15:30) and triggers celebration at 00:00',
    (WidgetTester tester) async {
      final _FakeTaskRepository repo = _FakeTaskRepository(<Task>[sampleTask]);
      final TaskListCubit taskCubit = buildTaskCubit(repo);
      final CategoryCubit catCubit = buildCategoryCubit();

      await taskCubit.loadTasks();
      await tester.pumpWidget(
        wrap(
          TaskTimerPage(
            task: sampleTask,
            tickDuration: const Duration(milliseconds: 25),
          ),
          taskCubit,
          catCubit,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('timer-edit-duration-btn')),
      );
      await tester.pumpAndSettle();

      expect(find.text('enter duration'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-hours')),
        '01',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-minutes')),
        '15',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-seconds')),
        '30',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('duration-input-confirm-btn')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('task-timer-primary-btn')),
      );
      await tester.pump();
      expect(find.text('01:15:30'), findsOneWidget);

      // Stop shows confirmation dialog; confirming resets to Set Timer.
      await tester.tap(find.byKey(const ValueKey<String>('timer-stop-btn')));
      await tester.pumpAndSettle();
      expect(find.text('Cancel timer?'), findsOneWidget);
      await tester.tap(find.text('cancel timer'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('timer-edit-duration-btn')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-hours')),
        '00',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-minutes')),
        '00',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-seconds')),
        '01',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('duration-input-confirm-btn')),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('task-timer-primary-btn')),
      );
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('00:00'), findsOneWidget);

      await taskCubit.close();
      await catCubit.close();
    },
  );

  testWidgets(
    'TaskDetailsPage shows start timer and mark done when pending and inProgress',
    (WidgetTester tester) async {
      final _FakeTaskRepository repo = _FakeTaskRepository(<Task>[sampleTask]);
      final TaskListCubit taskCubit = buildTaskCubit(repo);
      final CategoryCubit catCubit = buildCategoryCubit();

      await taskCubit.loadTasks();
      await tester.pumpWidget(
        wrap(TaskDetailsPage(task: sampleTask), taskCubit, catCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('start timer'), findsOneWidget);
      expect(find.text('mark done'), findsOneWidget);
      expect(find.text('Return to Pending'), findsNothing);
      expect(find.text('edit task'), findsOneWidget);

      final Task inProgressTask =
          sampleTask.copyWith(status: TaskStatus.inProgress);
      repo.tasks = <Task>[inProgressTask];
      await taskCubit.loadTasks();
      await tester.pumpWidget(
        wrap(TaskDetailsPage(task: inProgressTask), taskCubit, catCubit),
      );
      await tester.pumpAndSettle();

      expect(find.text('start timer'), findsOneWidget);
      expect(find.text('mark done'), findsOneWidget);
      expect(find.text('Return to Pending'), findsOneWidget);

      await taskCubit.close();
      await catCubit.close();
    },
  );
}
