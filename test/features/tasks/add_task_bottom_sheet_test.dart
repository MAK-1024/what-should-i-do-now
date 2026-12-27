import 'package:flutter/material.dart';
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
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/dialogs/add_task_bottom_sheet.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';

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
  String? lastCreatedTitle;
  String? lastCreatedCategoryId;
  int? lastCreatedDuration;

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
  }) async {
    lastCreatedTitle = title;
    lastCreatedCategoryId = categoryId;
    lastCreatedDuration = estimatedDuration;
    final Task created = Task(
      id: 'task-new',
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
      name: 'Health',
      color: '#FFB6AD',
      icon: 'heart',
      createdAt: now,
    ),
    Category(
      id: 'cat-2',
      userId: 'user-1',
      name: 'Work',
      color: '#B4D0FB',
      icon: 'work',
      createdAt: now,
    ),
  ];

  Widget buildSheetHost({
    required TaskListCubit taskListCubit,
    required CategoryCubit categoryCubit,
  }) {
    return MaterialApp(
      theme: buildLightTheme(),
      locale: const Locale('en'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (BuildContext context) => Center(
            child: ElevatedButton(
              onPressed: () => AddTaskBottomSheet.show(
                context,
                taskListCubit: taskListCubit,
                categoryCubit: categoryCubit,
              ),
              child: const Text('Open Sheet'),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
      'validates empty title and dispatches createTask with selected category and duration',
      (WidgetTester tester) async {
    final taskRepo = _FakeTaskRepository(<Task>[]);
    final taskListCubit = TaskListCubit(
      GetTasksUseCase(taskRepo),
      CreateTaskUseCase(taskRepo),
      UpdateTaskUseCase(taskRepo),
      DeleteTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      _FakeNotificationService(),
    );
    final categoryRepo = _FakeCategoryRepository(sampleCategories);
    final categoryCubit = CategoryCubit(
      GetCategoriesUseCase(categoryRepo),
      CreateCategoryUseCase(categoryRepo),
      DeleteCategoryUseCase(categoryRepo),
      UpdateCategoryUseCase(categoryRepo),
    );

    await taskListCubit.loadTasks();
    await categoryCubit.loadCategories();

    await tester.pumpWidget(
      buildSheetHost(
        taskListCubit: taskListCubit,
        categoryCubit: categoryCubit,
      ),
    );
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    // Submit empty -> validation error
    await tester.tap(find.widgetWithText(WsidButton, 'add task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a task title'), findsOneWidget);
    expect(taskRepo.lastCreatedTitle, isNull);

    // Enter title, select Work category, High priority, and 30 min duration
    await tester.enterText(
      find.byType(TextFormField).first,
      'Review PRs',
    );
    await tester.scrollUntilVisible(
      find.text('Work'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Work'));
    await tester.scrollUntilVisible(
      find.text('30 min'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('30 min'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(WsidButton, 'add task'));
    await tester.pumpAndSettle();

    expect(taskRepo.lastCreatedTitle, equals('Review PRs'));
    expect(taskRepo.lastCreatedCategoryId, equals('cat-2'));
    expect(taskRepo.lastCreatedDuration, equals(30));
    expect(find.text('Task added!'), findsOneWidget);

    await taskListCubit.close();
    await categoryCubit.close();
  });

  testWidgets(
      'allows adding unlimited pending tasks when 2 or more pending tasks already exist',
      (WidgetTester tester) async {
    final taskRepo = _FakeTaskRepository(<Task>[
      Task(
        id: 't1',
        userId: 'user-1',
        categoryId: 'cat-1',
        title: 'Task 1',
        status: TaskStatus.pending,
        createdAt: now,
        updatedAt: now,
      ),
      Task(
        id: 't2',
        userId: 'user-1',
        categoryId: 'cat-2',
        title: 'Task 2',
        status: TaskStatus.pending,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    final taskListCubit = TaskListCubit(
      GetTasksUseCase(taskRepo),
      CreateTaskUseCase(taskRepo),
      UpdateTaskUseCase(taskRepo),
      DeleteTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      _FakeNotificationService(),
    );
    final categoryRepo = _FakeCategoryRepository(sampleCategories);
    final categoryCubit = CategoryCubit(
      GetCategoriesUseCase(categoryRepo),
      CreateCategoryUseCase(categoryRepo),
      DeleteCategoryUseCase(categoryRepo),
      UpdateCategoryUseCase(categoryRepo),
    );

    await taskListCubit.loadTasks();
    await categoryCubit.loadCategories();

    await tester.pumpWidget(
      buildSheetHost(
        taskListCubit: taskListCubit,
        categoryCubit: categoryCubit,
      ),
    );
    await tester.tap(find.text('Open Sheet'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('pending-limit-banner')),
      findsNothing,
    );
    final WsidButton submitBtn = tester.widget<WsidButton>(
      find.widgetWithText(WsidButton, 'add task'),
    );
    expect(submitBtn.onPressed, isNotNull);

    await tester.enterText(find.byType(TextFormField).first, 'Task 3');
    await tester.tap(find.widgetWithText(WsidButton, 'add task'));
    await tester.pumpAndSettle();

    expect(taskRepo.lastCreatedTitle, equals('Task 3'));

    await taskListCubit.close();
    await categoryCubit.close();
  });
}
