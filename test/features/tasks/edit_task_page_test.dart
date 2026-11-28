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
import 'package:wsidappp/features/tasks/presentation/pages/edit_task_page.dart';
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
  _FakeTaskRepo(this.tasks);

  final List<Task> tasks;
  String? deletedTaskId;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(List<Task>.from(tasks));

  @override
  Future<Either<Failure, void>> deleteTask(String taskId) async {
    deletedTaskId = taskId;
    tasks.removeWhere((Task t) => t.id == taskId);
    return right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoryRepo implements CategoryRepository {
  _FakeCategoryRepo(this.categories);

  final List<Category> categories;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async =>
      right(categories);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'EditTaskPage shows destructive WsidConfirmationDialog and deletes on confirm',
    (WidgetTester tester) async {
      final now = DateTime(2026);
      final task = Task(
        id: 't1',
        userId: 'u1',
        categoryId: 'c1',
        title: 'Write docs',
        estimatedDuration: 20,
        createdAt: now,
        updatedAt: now,
      );
      final taskRepo = _FakeTaskRepo(<Task>[task]);
      final catRepo = _FakeCategoryRepo(<Category>[
        Category(
          id: 'c1',
          userId: 'u1',
          name: 'study',
          createdAt: now,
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
        _MockNotificationService(),
      );
      final categoryCubit = CategoryCubit(
        GetCategoriesUseCase(catRepo),
        CreateCategoryUseCase(catRepo),
        DeleteCategoryUseCase(catRepo),
      );
      await taskListCubit.loadTasks();
      await categoryCubit.loadCategories();

      await tester.pumpWidget(
        MultiBlocProvider(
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
            home: EditTaskPage(task: task),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('delete task'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(WsidConfirmationDialog), findsOneWidget);
      final WsidConfirmationDialog dialog =
          tester.widget<WsidConfirmationDialog>(
        find.byType(WsidConfirmationDialog),
      );
      expect(dialog.isDestructive, isTrue);
      expect(dialog.title, 'Delete Task');
      expect(dialog.message, 'Are you sure you want to delete "Write docs"?');
      expect(dialog.mascotAsset, AppAssets.hearbreak);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(taskRepo.deletedTaskId, isNull);

      await tester.tap(find.text('delete task'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(taskRepo.deletedTaskId, 't1');

      await taskListCubit.close();
      await categoryCubit.close();
    },
  );
}
