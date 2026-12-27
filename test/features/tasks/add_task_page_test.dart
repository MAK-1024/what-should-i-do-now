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
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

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
  String? createdTitle;
  String? createdCategoryId;
  String? createdDescription;
  TaskPriority? createdPriority;
  int? createdDuration;
  String? createdLink;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    String? categoryId,
    TaskStatus? status,
  }) async =>
      right(<Task>[]);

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
  }) async {
    createdCategoryId = categoryId;
    createdTitle = title;
    createdDescription = description;
    createdPriority = priority;
    createdDuration = estimatedDuration;
    createdLink = link;
    final now = DateTime(2026);
    return right(
      Task(
        id: 't1',
        userId: 'u1',
        categoryId: categoryId,
        title: title,
        description: description,
        priority: priority,
        estimatedDuration: estimatedDuration,
        link: link,
        createdAt: now,
        updatedAt: now,
      ),
    );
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
    'AddTaskPage renders subscreen layout matching Figma and saves task',
    (WidgetTester tester) async {
      final taskRepo = _FakeTaskRepo();
      final catRepo = _FakeCategoryRepo(<Category>[
        Category(
          id: 'c1',
          userId: 'u1',
          name: 'study',
          createdAt: DateTime(2026),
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
      await categoryCubit.loadCategories();

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<TaskListCubit>.value(value: taskListCubit),
            BlocProvider<CategoryCubit>.value(value: categoryCubit),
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
            home: const AddTaskPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(WsidAppBar), findsOneWidget);
      expect(find.text('add task'), findsOneWidget);
      expect(find.text('task name *', findRichText: true), findsOneWidget);
      expect(find.text('notes', findRichText: true), findsOneWidget);
      expect(find.text('notes *', findRichText: true), findsNothing);
      expect(find.text('link', findRichText: true), findsOneWidget);
      expect(find.text('link *', findRichText: true), findsNothing);
      expect(find.text('keep it short'), findsOneWidget);
      expect(find.text('save task'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'read 10 pages'),
        'Read chapter 4',
      );
      await tester.tap(find.text('save task'));
      await tester.pumpAndSettle();

      expect(taskRepo.createdTitle, 'Read chapter 4');
      expect(taskRepo.createdCategoryId, isNull);
      expect(taskRepo.createdPriority, TaskPriority.medium);
      expect(taskRepo.createdDuration, isNull);

      await taskListCubit.close();
      await categoryCubit.close();
    },
  );
}
