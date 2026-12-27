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
import 'package:wsidappp/features/tasks/presentation/pages/add_task_page.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_selection_chip.dart';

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
  int? lastDuration;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(<Task>[]);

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
    lastDuration = estimatedDuration;
    return right(
      Task(
        id: 't1',
        userId: 'u1',
        categoryId: categoryId,
        title: title,
        estimatedDuration: estimatedDuration,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
  }
}

class _FakeNotificationService extends Fake implements NotificationService {}

void main() {
  testWidgets(
      'AddTaskPage custom time dialog adds and selects custom duration chip and submits it',
      (WidgetTester tester) async {
    final now = DateTime.utc(2026);
    final categoryRepo = _FakeCategoryRepository(<Category>[
      Category(
        id: 'cat-1',
        userId: 'u1',
        name: 'Work',
        createdAt: now,
      ),
    ]);
    final taskRepo = _FakeTaskRepository();
    final categoryCubit = CategoryCubit(
      GetCategoriesUseCase(categoryRepo),
      CreateCategoryUseCase(categoryRepo),
      DeleteCategoryUseCase(categoryRepo),
      UpdateCategoryUseCase(categoryRepo),
    );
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

    await categoryCubit.loadCategories();
    await taskListCubit.loadTasks();

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<CategoryCubit>.value(value: categoryCubit),
          BlocProvider<TaskListCubit>.value(value: taskListCubit),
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
          home: const AddTaskPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Enter title
    await tester.enterText(find.byType(TextFormField).first, 'Deep focus');

    // Scroll down to the "+" custom duration chip (the second TaskSelectionChip.add)
    final addChips = find.byWidgetPredicate(
      (Widget w) => w is TaskSelectionChip && w.label == null,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(addChips.last);
    await tester.pumpAndSettle();

    await tester.tap(addChips.last);
    await tester.pumpAndSettle();

    // Enter 25 in custom time dialog and tap Save
    await tester.enterText(find.byType(TextField).last, '25');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Custom chip "25 min" should now be visible and selected
    expect(find.text('25 min'), findsOneWidget);

    // Submit form
    await tester.tap(find.text('save task'));
    await tester.pumpAndSettle();

    expect(taskRepo.lastDuration, equals(25));

    await categoryCubit.close();
    await taskListCubit.close();
  });
}
