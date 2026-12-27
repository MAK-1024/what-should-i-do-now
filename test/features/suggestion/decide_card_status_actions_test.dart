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
import 'package:wsidappp/features/suggestion/presentation/widgets/home_suggestion_page_widgets/cards/active_task_card.dart';
import 'package:wsidappp/features/suggestion/presentation/widgets/home_suggestion_page_widgets/cards/suggestion_decider_card.dart';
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

class _FakeTaskRepo implements TaskRepository {
  _FakeTaskRepo(this.tasks);

  List<Task> tasks;
  int completeCalls = 0;
  int returnToPoolCalls = 0;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(tasks);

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
  Future<Either<Failure, Task>> takeTask(String taskId) async =>
      right(tasks.first.copyWith(status: TaskStatus.inProgress));

  @override
  Future<Either<Failure, Task>> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) async {
    completeCalls++;
    final Task done = tasks.first.copyWith(status: TaskStatus.completed);
    tasks = <Task>[done];
    return right(done);
  }

  @override
  Future<Either<Failure, Task>> returnToPool(String taskId) async {
    returnToPoolCalls++;
    final Task pending = tasks.first.copyWith(status: TaskStatus.pending);
    tasks = <Task>[pending];
    return right(pending);
  }
}

class _FakeCategoryRepo implements CategoryRepository {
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
  final Task pendingTask = Task(
    id: 'task-1',
    userId: 'user-1',
    categoryId: 'cat-1',
    title: 'water the plants',
    estimatedDuration: 25,
    status: TaskStatus.pending,
    createdAt: now,
    updatedAt: now,
  );

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: buildLightTheme(),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets(
    'SuggestionDeciderCard hides start timer and mark done while task is pending',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        wrap(
          SuggestionDeciderCard(
            candidates: <Task>[pendingTask],
            winner: pendingTask,
            onDoIt: (_) {},
            onMarkDone: (_) {},
            onRollAgain: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('start now'), findsOneWidget);
      expect(find.text('pick another'), findsOneWidget);
      expect(find.text('start timer'), findsNothing);
      expect(find.text('mark done'), findsNothing);
    },
  );

  testWidgets(
    'ActiveTaskCard renders start timer, mark done, and return to pending and triggers each action',
    (WidgetTester tester) async {
      final Task inProgressTask =
          pendingTask.copyWith(status: TaskStatus.inProgress);
      final _FakeTaskRepo repo = _FakeTaskRepo(<Task>[inProgressTask]);
      final TaskListCubit taskCubit = TaskListCubit(
        GetTasksUseCase(repo),
        CreateTaskUseCase(repo),
        UpdateTaskUseCase(repo),
        DeleteTaskUseCase(repo),
        TakeTaskUseCase(repo),
        CompleteTaskUseCase(repo),
        ReturnTaskToPoolUseCase(repo),
        _FakeNotificationService(),
      );
      final _FakeCategoryRepo catRepo = _FakeCategoryRepo();
      final CategoryCubit catCubit = CategoryCubit(
        GetCategoriesUseCase(catRepo),
        CreateCategoryUseCase(catRepo),
        DeleteCategoryUseCase(catRepo),
        UpdateCategoryUseCase(catRepo),
      );

      await taskCubit.loadTasks();
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<TaskListCubit>.value(value: taskCubit),
            BlocProvider<CategoryCubit>.value(value: catCubit),
          ],
          child: wrap(ActiveTaskCard(task: inProgressTask)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('start timer'), findsOneWidget);
      expect(find.text('mark done'), findsOneWidget);
      expect(find.text('Return to Pending'), findsOneWidget);

      await tester.tap(find.text('Return to Pending'));
      await tester.pumpAndSettle();
      expect(repo.returnToPoolCalls, 1);

      await tester.tap(find.text('mark done'));
      await tester.pumpAndSettle();
      expect(repo.completeCalls, 1);

      await tester.tap(find.text('start timer'));
      await tester.pumpAndSettle();
      expect(find.text('set timer'), findsOneWidget);

      await taskCubit.close();
      await catCubit.close();
    },
  );
}
