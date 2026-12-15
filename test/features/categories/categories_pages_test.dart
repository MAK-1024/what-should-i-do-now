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
import 'package:wsidappp/features/categories/presentation/pages/add_category_page.dart';
import 'package:wsidappp/features/categories/presentation/pages/categories_page.dart';
import 'package:wsidappp/features/categories/presentation/widgets/categories_page_widgets/cards/category_add_grid_card.dart';
import 'package:wsidappp/features/categories/presentation/widgets/categories_page_widgets/cards/category_grid_card.dart';
import 'package:wsidappp/features/categories/presentation/widgets/categories_page_widgets/cards/category_preview_card.dart';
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
  }) async {
    final Category created = Category(
      id: 'cat-new',
      userId: 'user-1',
      name: name,
      color: color,
      icon: icon,
      createdAt: DateTime.utc(2026),
    );
    categories.add(created);
    return right(created);
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async =>
      right(category);

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) async {
    categories.removeWhere((Category c) => c.id == categoryId);
    return right(null);
  }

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
      right(tasks);
}

class _FakeNotificationService extends Fake implements NotificationService {}

void main() {
  final DateTime now = DateTime.utc(2026);

  CategoryCubit buildCategoryCubit(List<Category> initialCategories) {
    final repo = _FakeCategoryRepository(initialCategories);
    return CategoryCubit(
      GetCategoriesUseCase(repo),
      CreateCategoryUseCase(repo),
      DeleteCategoryUseCase(repo),
      UpdateCategoryUseCase(repo),
    );
  }

  TaskListCubit buildTaskListCubit(List<Task> initialTasks) {
    final repo = _FakeTaskRepository(initialTasks);
    return TaskListCubit(
      GetTasksUseCase(repo),
      CreateTaskUseCase(repo),
      UpdateTaskUseCase(repo),
      DeleteTaskUseCase(repo),
      TakeTaskUseCase(repo),
      CompleteTaskUseCase(repo),
      ReturnTaskToPoolUseCase(repo),
      _FakeNotificationService(),
    );
  }

  Widget wrapWithApp({
    required Widget child,
    required CategoryCubit categoryCubit,
    TaskListCubit? taskListCubit,
  }) {
    final providers = <BlocProvider<dynamic>>[
      BlocProvider<CategoryCubit>.value(value: categoryCubit),
      if (taskListCubit != null)
        BlocProvider<TaskListCubit>.value(value: taskListCubit),
    ];

    return MultiBlocProvider(
      providers: providers,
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
        home: child,
      ),
    );
  }

  testWidgets(
      'CategoriesPage renders singular/plural summary, category grid cards, and dashed add tile',
      (WidgetTester tester) async {
    final categories = <Category>[
      Category(
        id: 'cat-1',
        userId: 'user-1',
        name: 'Health',
        color: '#FFB6AD',
        icon: 'heart',
        createdAt: now,
      ),
    ];
    final tasks = <Task>[
      Task(
        id: 'task-1',
        userId: 'user-1',
        categoryId: 'cat-1',
        title: 'Drink water',
        status: TaskStatus.pending,
        createdAt: now,
        updatedAt: now,
      ),
      Task(
        id: 'task-2',
        userId: 'user-1',
        categoryId: 'cat-1',
        title: 'Old completed task',
        status: TaskStatus.completed,
        createdAt: now,
        updatedAt: now,
      ),
      Task(
        id: 'task-3',
        userId: 'user-1',
        categoryId: 'cat-1',
        title: 'Old archived task',
        status: TaskStatus.archived,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final categoryCubit = buildCategoryCubit(categories);
    final taskListCubit = buildTaskListCubit(tasks);

    await tester.pumpWidget(
      wrapWithApp(
        categoryCubit: categoryCubit,
        taskListCubit: taskListCubit,
        child: const CategoriesPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 category · 1 task'), findsOneWidget);
    expect(find.byType(CategoryGridCard), findsOneWidget);
    expect(find.byType(CategoryAddGridCard), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('1 task'), findsOneWidget);
    expect(find.text('add category'), findsOneWidget);

    await categoryCubit.close();
    await taskListCubit.close();
  });

  testWidgets(
      'AddCategoryPage updates live preview and validates empty category name',
      (WidgetTester tester) async {
    final categoryCubit = buildCategoryCubit(<Category>[]);

    await tester.pumpWidget(
      wrapWithApp(
        categoryCubit: categoryCubit,
        child: const AddCategoryPage(),
      ),
    );
    await tester.pumpAndSettle();

    // Submit empty form -> validation error (TextFormField is at top of ListView)
    await tester.tap(find.text('save category'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a category name'), findsOneWidget);

    // Enter a category name
    await tester.enterText(find.byType(TextFormField), 'Reading');
    await tester.pumpAndSettle();

    // Scroll to preview card (below the fold on default 800x600 test surface)
    await tester.scrollUntilVisible(
      find.byType(CategoryPreviewCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.byType(CategoryPreviewCard), findsOneWidget);
    expect(find.text('0 tasks'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CategoryPreviewCard),
        matching: find.text('Reading'),
      ),
      findsOneWidget,
    );

    await categoryCubit.close();
  });
}
