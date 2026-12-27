import 'dart:async';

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
import 'package:wsidappp/features/suggestion/domain/repositories/suggestion_repository.dart';
import 'package:wsidappp/features/suggestion/domain/usecases/get_random_suggestion_use_case.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_cubit.dart';
import 'package:wsidappp/features/suggestion/presentation/pages/home_suggestion_page.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';
import 'package:wsidappp/features/tasks/domain/usecases/complete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/create_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/delete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/get_active_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/get_tasks_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/return_task_to_pool_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/take_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/update_task_use_case.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';

class _FakeSuggestionRepository implements SuggestionRepository {
  _FakeSuggestionRepository(this.tasks);

  final List<Task> tasks;

  @override
  Future<Either<Failure, Task?>> getRandomSuggestion({
    String? categoryId,
    List<String> excludeTaskIds = const <String>[],
  }) async {
    final List<Task> eligible = tasks.where((Task t) {
      if (t.status != TaskStatus.pending) return false;
      if (categoryId != null && t.categoryId != categoryId) return false;
      if (excludeTaskIds.contains(t.id)) return false;
      return true;
    }).toList(growable: false);
    if (eligible.isEmpty) return right(null);
    return right(eligible.first);
  }
}

class _FakeCategoryRepository implements CategoryRepository {
  _FakeCategoryRepository(this.categories);

  final List<Category> categories;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async =>
      right(categories);

  @override
  Future<Either<Failure, Category>> createCategory({
    required String name,
    String? color,
    String? icon,
  }) async =>
      right(categories.first);

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async =>
      right(category);

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) async =>
      right(null);

  @override
  Future<Either<Failure, List<Category>>> restoreDefaultCategories() async =>
      right(categories);
}

class _FakeTaskRepository extends Fake implements TaskRepository {
  _FakeTaskRepository(this.tasks);

  final List<Task> tasks;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(List<Task>.of(tasks));

  @override
  Future<Either<Failure, Task?>> getActiveTask() async => right(null);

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
    final Task created = Task(
      id: 'task-${tasks.length + 1}',
      userId: 'user-1',
      categoryId: categoryId,
      title: title,
      description: description,
      priority: priority,
      estimatedDuration: estimatedDuration,
      link: link,
      status: TaskStatus.pending,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
    tasks.add(created);
    return right(created);
  }
}

class _FakeNotificationService extends Fake implements NotificationService {}

void main() {
  final DateTime now = DateTime.utc(2026);
  final List<Category> sampleCategories = <Category>[
    Category(
      id: 'cat-1',
      userId: 'user-1',
      name: 'Work',
      color: '#B4D0FB',
      icon: 'work',
      createdAt: now,
    ),
  ];

  Widget buildPage({
    required SuggestionCubit suggestionCubit,
    required TaskListCubit taskListCubit,
    required CategoryCubit categoryCubit,
  }) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<TaskListCubit>.value(value: taskListCubit),
        BlocProvider<CategoryCubit>.value(value: categoryCubit),
      ],
      child: MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HomeSuggestionPage(suggestionCubit: suggestionCubit),
      ),
    );
  }

  testWidgets(
      'pull-to-refresh from empty state returns Decide UI to default placeholder',
      (WidgetTester tester) async {
    final tasks = <Task>[];
    final suggestionRepo = _FakeSuggestionRepository(tasks);
    final taskRepo = _FakeTaskRepository(tasks);
    final categoryRepo = _FakeCategoryRepository(sampleCategories);
    final notificationService = _FakeNotificationService();

    final suggestionCubit = SuggestionCubit(
      GetRandomSuggestionUseCase(suggestionRepo),
      GetActiveTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      notificationService,
    );
    final taskListCubit = TaskListCubit(
      GetTasksUseCase(taskRepo),
      CreateTaskUseCase(taskRepo),
      UpdateTaskUseCase(taskRepo),
      DeleteTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      notificationService,
    );
    final categoryCubit = CategoryCubit(
      GetCategoriesUseCase(categoryRepo),
      CreateCategoryUseCase(categoryRepo),
      DeleteCategoryUseCase(categoryRepo),
      UpdateCategoryUseCase(categoryRepo),
    );

    await tester.pumpWidget(
      buildPage(
        suggestionCubit: suggestionCubit,
        taskListCubit: taskListCubit,
        categoryCubit: categoryCubit,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Default placeholder visible
    expect(find.text("Can't decide? We've got you!"), findsOneWidget);

    // Trigger pickForMe with no pending tasks -> empty state
    unawaited(suggestionCubit.pickForMe(minAnimationDuration: Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('no tasks ... yet!'), findsOneWidget);

    // Pull-to-refresh
    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 300),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text("Can't decide? We've got you!"), findsOneWidget);

    await suggestionCubit.close();
    await taskListCubit.close();
    await categoryCubit.close();
  });

  testWidgets(
      'adding a task while on empty state resets Decide UI back to default placeholder',
      (WidgetTester tester) async {
    final tasks = <Task>[];
    final suggestionRepo = _FakeSuggestionRepository(tasks);
    final taskRepo = _FakeTaskRepository(tasks);
    final categoryRepo = _FakeCategoryRepository(sampleCategories);
    final notificationService = _FakeNotificationService();

    final suggestionCubit = SuggestionCubit(
      GetRandomSuggestionUseCase(suggestionRepo),
      GetActiveTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      notificationService,
    );
    final taskListCubit = TaskListCubit(
      GetTasksUseCase(taskRepo),
      CreateTaskUseCase(taskRepo),
      UpdateTaskUseCase(taskRepo),
      DeleteTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      notificationService,
    );
    final categoryCubit = CategoryCubit(
      GetCategoriesUseCase(categoryRepo),
      CreateCategoryUseCase(categoryRepo),
      DeleteCategoryUseCase(categoryRepo),
      UpdateCategoryUseCase(categoryRepo),
    );

    await tester.pumpWidget(
      buildPage(
        suggestionCubit: suggestionCubit,
        taskListCubit: taskListCubit,
        categoryCubit: categoryCubit,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    unawaited(suggestionCubit.pickForMe(minAnimationDuration: Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('no tasks ... yet!'), findsOneWidget);

    // Tap "add a task" from the empty state
    await tester.tap(find.widgetWithText(WsidButton, 'add a task'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Fill title and save
    await tester.enterText(find.byType(TextFormField).first, 'Write tests');
    await tester.tap(find.text('save task'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Returned to HomeSuggestionPage showing default "Can't decide?" placeholder
    expect(find.text("Can't decide? We've got you!"), findsOneWidget);

    await suggestionCubit.close();
    await taskListCubit.close();
    await categoryCubit.close();
  });
}
