import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/restore_default_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/update_category_use_case.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/pages/add_category_page.dart';
import 'package:wsidappp/features/categories/presentation/pages/categories_page.dart';
import 'package:wsidappp/features/categories/presentation/pages/edit_category_page.dart';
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
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';

class _MockNotificationService implements NotificationService {
  @override
  Future<void> cancelTaskTimer() async {}

  @override
  Future<void> scheduleTaskTimer(Task task) async {}

  @override
  Future<void> showTaskCompletedCelebration(Task task) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTaskRepo implements TaskRepository {
  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async => right(<Task>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryRepo implements CategoryRepository {
  _FakeCategoryRepo(this.categories);

  final List<Category> categories;
  Category? lastUpdated;
  String? lastDeletedId;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async =>
      right(List<Category>.from(categories));

  @override
  Future<Either<Failure, Category>> createCategory({
    required String name,
    String? color,
    String? icon,
  }) async {
    final created = Category(
      id: 'c_new',
      userId: 'u1',
      name: name,
      color: color,
      icon: icon,
      createdAt: DateTime(2026),
    );
    categories.add(created);
    return right(created);
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async {
    lastUpdated = category;
    final idx = categories.indexWhere((c) => c.id == category.id);
    if (idx >= 0) categories[idx] = category;
    return right(category);
  }

  bool restoreCalled = false;

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) async {
    lastDeletedId = categoryId;
    categories.removeWhere((c) => c.id == categoryId);
    return right(null);
  }

  @override
  Future<Either<Failure, List<Category>>> restoreDefaultCategories() async {
    restoreCalled = true;
    return right(List<Category>.from(categories));
  }
}

void main() {
  Widget wrapWithShell({
    required _FakeCategoryRepo categoryRepo,
    required CategoryCubit categoryCubit,
    required TaskListCubit taskListCubit,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CategoryCubit>.value(value: categoryCubit),
        BlocProvider<TaskListCubit>.value(value: taskListCubit),
      ],
      child: MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        // Simulates a nested navigator inside AppShell's bottom navbar scaffold.
        home: Scaffold(
          bottomNavigationBar: const SizedBox(
            height: 56,
            child: Center(child: Text('shell-navbar')),
          ),
          body: Navigator(
            onGenerateRoute: (_) =>
                MaterialPageRoute<void>(builder: (_) => const CategoriesPage()),
          ),
        ),
      ),
    );
  }

  Future<
    ({
      _FakeCategoryRepo catRepo,
      CategoryCubit catCubit,
      TaskListCubit taskCubit,
    })
  >
  createDeps() async {
    final catRepo = _FakeCategoryRepo(<Category>[
      Category(
        id: 'c1',
        userId: 'u1',
        name: 'Work',
        color: '#FFB6AD',
        icon: 'work',
        createdAt: DateTime(2026),
      ),
    ]);
    final catCubit = CategoryCubit(
      GetCategoriesUseCase(catRepo),
      CreateCategoryUseCase(catRepo),
      DeleteCategoryUseCase(catRepo),
      UpdateCategoryUseCase(catRepo),
      null,
      RestoreDefaultCategoriesUseCase(catRepo),
    );
    final taskRepo = _FakeTaskRepo();
    final taskCubit = TaskListCubit(
      GetTasksUseCase(taskRepo),
      CreateTaskUseCase(taskRepo),
      UpdateTaskUseCase(taskRepo),
      DeleteTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      _MockNotificationService(),
    );
    return (catRepo: catRepo, catCubit: catCubit, taskCubit: taskCubit);
  }

  testWidgets('add category opens as root subpage outside shell navbar', (
    tester,
  ) async {
    final deps = await createDeps();

    await tester.pumpWidget(
      wrapWithShell(
        categoryRepo: deps.catRepo,
        categoryCubit: deps.catCubit,
        taskListCubit: deps.taskCubit,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('shell-navbar'), findsOneWidget);

    await tester.tap(find.text('add category'));
    await tester.pumpAndSettle();

    expect(find.byType(AddCategoryPage), findsOneWidget);
    expect(find.text('shell-navbar'), findsNothing);
    expect(find.text('save category'), findsOneWidget);

    await deps.catCubit.close();
    await deps.taskCubit.close();
  });

  testWidgets(
    'long pressing category shows edit and delete; edit saves changes',
    (tester) async {
      final deps = await createDeps();

      await tester.pumpWidget(
        wrapWithShell(
          categoryRepo: deps.catRepo,
          categoryCubit: deps.catCubit,
          taskListCubit: deps.taskCubit,
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Work'));
      await tester.pumpAndSettle();

      expect(find.text('edit category'), findsOneWidget);
      expect(find.text('Delete Category'), findsOneWidget);

      await tester.tap(find.text('edit category'));
      await tester.pumpAndSettle();

      expect(find.byType(EditCategoryPage), findsOneWidget);
      expect(find.text('shell-navbar'), findsNothing);
      expect(find.text('Save changes'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'Deep Work');
      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      expect(deps.catRepo.lastUpdated?.name, 'Deep Work');
      expect(find.text('Deep Work'), findsOneWidget);

      await deps.catCubit.close();
      await deps.taskCubit.close();
    },
  );

  testWidgets('long pressing category delete option confirms and deletes', (
    tester,
  ) async {
    final deps = await createDeps();

    await tester.pumpWidget(
      wrapWithShell(
        categoryRepo: deps.catRepo,
        categoryCubit: deps.catCubit,
        taskListCubit: deps.taskCubit,
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Work'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete Category'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(WsidConfirmationDialog), findsOneWidget);
    final dialog = tester.widget<WsidConfirmationDialog>(
      find.byType(WsidConfirmationDialog),
    );
    expect(dialog.isDestructive, isTrue);
    expect(dialog.title, 'Delete Category');
    expect(
      dialog.message,
      'Are you sure you want to delete "Work"? All tasks inside this category will be permanently deleted.',
    );
    expect(dialog.mascotAsset, AppAssets.hearbreak);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(deps.catRepo.lastDeletedId, 'c1');

    await deps.catCubit.close();
    await deps.taskCubit.close();
  });

  testWidgets('tapping restore default categories triggers restore and snackbar',
      (tester) async {
    final deps = await createDeps();

    await tester.pumpWidget(
      wrapWithShell(
        categoryRepo: deps.catRepo,
        categoryCubit: deps.catCubit,
        taskListCubit: deps.taskCubit,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('restore-default-categories-button')),
    );
    await tester.pumpAndSettle();

    expect(deps.catRepo.restoreCalled, isTrue);
    expect(find.text('Default categories restored'), findsOneWidget);

    await deps.catCubit.close();
    await deps.taskCubit.close();
  });
}
