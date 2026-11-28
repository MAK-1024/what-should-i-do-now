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
import 'package:wsidappp/features/tasks/presentation/pages/tasks_page.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/dialogs/task_filter_sheet.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_selection_chip.dart';
import 'package:wsidappp/shared/widgets/wsid_icon_button.dart';
import 'package:wsidappp/shared/widgets/wsid_task_row.dart';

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
  _FakeTaskRepo({this.tasks = const []});
  final List<Task> tasks;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async => right(tasks);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryRepo implements CategoryRepository {
  _FakeCategoryRepo({this.categories = const []});
  final List<Category> categories;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async => right(categories);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget buildWidget({
    List<Task> tasks = const [],
    List<Category> categories = const [],
  }) {
    final taskRepo = _FakeTaskRepo(tasks: tasks);
    final catRepo = _FakeCategoryRepo(categories: categories);
    final notifService = _MockNotificationService();

    final taskListCubit = TaskListCubit(
      GetTasksUseCase(taskRepo),
      CreateTaskUseCase(taskRepo),
      UpdateTaskUseCase(taskRepo),
      DeleteTaskUseCase(taskRepo),
      TakeTaskUseCase(taskRepo),
      CompleteTaskUseCase(taskRepo),
      ReturnTaskToPoolUseCase(taskRepo),
      notifService,
    );

    final catCubit = CategoryCubit(
      GetCategoriesUseCase(catRepo),
      CreateCategoryUseCase(catRepo),
      DeleteCategoryUseCase(catRepo),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider<TaskListCubit>.value(value: taskListCubit),
        BlocProvider<CategoryCubit>.value(value: catCubit),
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
        home: const TasksPage(),
      ),
    );
  }

  testWidgets(
    'tapping filter icon button opens TaskFilterSheet, applying filters updates view and shows active filter badges',
    (WidgetTester tester) async {
      final now = DateTime(2026);
      final categories = [
        Category(id: 'c1', userId: 'u1', name: 'design', color: '#B4D0FB', icon: 'heart', createdAt: now, updatedAt: now),
        Category(id: 'c2', userId: 'u1', name: 'home', color: '#FFB6AD', icon: 'home', createdAt: now, updatedAt: now),
      ];
      final tasks = [
        Task(id: 't1', userId: 'u1', categoryId: 'c1', title: 'Design task', priority: TaskPriority.high, createdAt: now, updatedAt: now),
        Task(id: 't2', userId: 'u1', categoryId: 'c2', title: 'Home task', priority: TaskPriority.low, createdAt: now, updatedAt: now),
      ];

      await tester.pumpWidget(buildWidget(tasks: tasks, categories: categories));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(WsidTaskRow), findsNWidgets(2));

      // Tap filter icon button
      await tester.tap(find.byType(WsidIconButton));
      await tester.pumpAndSettle();

      // Verify bottom sheet appears
      expect(find.byType(TaskFilterSheet), findsOneWidget);
      expect(find.text('filter your tasks'), findsOneWidget);
      expect(find.text('find your tasks easily'), findsOneWidget);

      // Select 'design' category chip
      final designChip = find.descendant(
        of: find.byType(TaskSelectionChip),
        matching: find.text('design'),
      );
      expect(designChip, findsOneWidget);
      await tester.tap(designChip);
      await tester.pumpAndSettle();

      // Tap apply
      await tester.tap(find.text('apply'));
      await tester.pumpAndSettle();

      // Bottom sheet closed
      expect(find.byType(TaskFilterSheet), findsNothing);

      // Active filter chip 'design' should now be visible on TasksPage
      expect(find.text('design'), findsWidgets);
      expect(find.text('reset filter'), findsOneWidget);

      // Only t1 should be visible now
      expect(find.byType(WsidTaskRow), findsNWidgets(1));
      expect(find.text('Design task'), findsOneWidget);
      expect(find.text('Home task'), findsNothing);

      // Tap reset filter
      await tester.tap(find.text('reset filter'));
      await tester.pumpAndSettle();

      // Both tasks visible again, reset filter gone
      expect(find.text('reset filter'), findsNothing);
      expect(find.byType(WsidTaskRow), findsNWidgets(2));
    },
  );
}
