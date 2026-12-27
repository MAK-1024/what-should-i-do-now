import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/notifications/task_reminder_service.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/update_category_use_case.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/pages/category_tasks_page.dart';
import 'package:wsidappp/features/suggestion/domain/repositories/suggestion_repository.dart';
import 'package:wsidappp/features/suggestion/domain/usecases/get_random_suggestion_use_case.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_cubit.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_state.dart';
import 'package:wsidappp/features/tasks/data/repositories/task_repository_impl.dart';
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
import 'package:wsidappp/features/tasks/presentation/pages/add_task_page.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/sections/task_group_list_section.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/cards/task_detail_hero_card.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/sections/task_form_body.dart';

class _FakeReminderService extends Fake implements TaskReminderService {
  final List<({String taskId, String taskTitle, DateTime scheduledAt})>
      scheduled =
      <({String taskId, String taskTitle, DateTime scheduledAt})>[];
  final List<String> cancelled = <String>[];

  @override
  Future<void> scheduleRecurringTaskNotification({
    required String taskId,
    required String taskTitle,
    required DateTime scheduledAt,
    String? title,
    String? body,
  }) async {
    scheduled.add((
      taskId: taskId,
      taskTitle: taskTitle,
      scheduledAt: scheduledAt,
    ));
  }

  @override
  Future<void> cancelTaskNotification(String taskId) async {
    cancelled.add(taskId);
  }
}

/// Minimal in-memory fake for [SupabaseClient] that handles `from('tasks')`
/// update / insert / delete calls used by [TaskRepositoryImpl].
class _FakeSupabaseClient extends Fake implements SupabaseClient {
  _FakeSupabaseClient(this.rows);

  final List<Map<String, dynamic>> rows;
  int _seq = 100;

  @override
  SupabaseQueryBuilder from(String table) => _FakeQueryBuilder(this);
}

class _FakeQueryBuilder extends Fake implements SupabaseQueryBuilder {
  _FakeQueryBuilder(this.client);

  final _FakeSupabaseClient client;

  @override
  PostgrestFilterBuilder<dynamic> update(Map<dynamic, dynamic> values) =>
      _FakeFilterBuilder(
        client,
        op: 'update',
        payload: Map<String, dynamic>.from(values),
      );

  @override
  PostgrestFilterBuilder<dynamic> insert(
    Object values, {
    bool defaultToNull = true,
  }) =>
      _FakeFilterBuilder(
        client,
        op: 'insert',
        payload: Map<String, dynamic>.from(values as Map<dynamic, dynamic>),
      );

  @override
  PostgrestFilterBuilder<dynamic> delete() =>
      _FakeFilterBuilder(client, op: 'delete');
}

class _FakeFilterBuilder extends Fake
    implements PostgrestFilterBuilder<dynamic> {
  _FakeFilterBuilder(
    this.client, {
    required this.op,
    this.payload,
  });

  final _FakeSupabaseClient client;
  final String op;
  final Map<String, dynamic>? payload;
  final List<String> _eqIds = <String>[];

  @override
  PostgrestFilterBuilder<dynamic> eq(String column, Object value) {
    if (column == 'id') _eqIds.add(value as String);
    return this;
  }

  @override
  PostgrestTransformBuilder<PostgrestList> select([String columns = '*']) =>
      _FakeTransformBuilder(_execute());

  Map<String, dynamic>? _execute() {
    final String? eqId = _eqIds.isEmpty ? null : _eqIds.last;
    if (op == 'update') {
      for (final Map<String, dynamic> row in client.rows) {
        if (row['id'] == eqId) {
          row.addAll(payload!);
          return Map<String, dynamic>.from(row);
        }
      }
      return null;
    }
    if (op == 'insert') {
      final Map<String, dynamic> inserted = <String, dynamic>{
        'id': 'generated-${++client._seq}',
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
        ...payload!,
      };
      client.rows.add(inserted);
      return Map<String, dynamic>.from(inserted);
    }
    if (op == 'delete') {
      client.rows.removeWhere((Map<String, dynamic> r) => r['id'] == eqId);
    }
    return null;
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(dynamic value) onValue, {
    Function? onError,
  }) {
    _execute();
    return Future<dynamic>.value(null).then(onValue, onError: onError);
  }
}

class _FakeTransformBuilder extends Fake
    implements PostgrestTransformBuilder<PostgrestList> {
  _FakeTransformBuilder(this._result);

  final Map<String, dynamic>? _result;

  @override
  PostgrestTransformBuilder<Map<String, dynamic>?> maybeSingle() =>
      _FakeSingleBuilder(_result);
}

class _FakeSingleBuilder extends Fake
    implements PostgrestTransformBuilder<Map<String, dynamic>?> {
  _FakeSingleBuilder(this._result);

  final Map<String, dynamic>? _result;

  @override
  Future<R> then<R>(
    FutureOr<R> Function(Map<String, dynamic>? value) onValue, {
    Function? onError,
  }) =>
      Future<Map<String, dynamic>?>.value(_result).then(
        onValue,
        onError: onError,
      );
}

class _FakeSuggestionRepo implements SuggestionRepository {
  _FakeSuggestionRepo(this.pool);

  final List<Task> pool;

  @override
  Future<Either<Failure, Task?>> getRandomSuggestion({
    String? categoryId,
    List<String> excludeTaskIds = const <String>[],
  }) async {
    for (final Task t in pool) {
      if (!excludeTaskIds.contains(t.id)) {
        return right(t);
      }
    }
    return right(null);
  }
}

class _FakeTaskRepo extends Fake implements TaskRepository {
  @override
  Future<Either<Failure, Task?>> getActiveTask() async => right(null);
}

class _FakeNotificationService extends Fake implements NotificationService {
  @override
  Future<void> cancelTaskTimer() async {}

  @override
  Future<void> showTaskCompletedCelebration(Task task) async {}
}

class _InMemoryTaskRepo extends Fake implements TaskRepository {
  _InMemoryTaskRepo(this.tasks);

  final List<Task> tasks;

  @override
  Future<Either<Failure, List<Task>>> getTasks({
    TaskStatus? status,
    String? categoryId,
    String? searchQuery,
  }) async =>
      right(List<Task>.from(tasks));

  @override
  Future<Either<Failure, Task>> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) async {
    final int idx = tasks.indexWhere((Task t) => t.id == taskId);
    final Task original = tasks[idx];
    final DateTime now = DateTime.now();
    final Task completed = original.copyWith(
      status: TaskStatus.completed,
      completedAt: now,
      completedDurationSeconds: completedDurationSeconds,
    );
    tasks[idx] = completed;
    if (original.repeatInterval != RepeatInterval.none) {
      tasks.add(
        original.copyWith(
          id: '${original.id}-next',
          status: TaskStatus.pending,
          nextDueAt: now.add(const Duration(days: 1)),
        ),
      );
    }
    return right(completed);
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

void main() {
  group('TaskRepositoryImpl.computeNextDueAt', () {
    test('calculates daily, weekly, and clamped monthly dates', () {
      final DateTime jan31 = DateTime.utc(2026, 1, 31, 10, 30);
      expect(
        TaskRepositoryImpl.computeNextDueAt(jan31, RepeatInterval.daily),
        DateTime.utc(2026, 2, 1, 10, 30),
      );
      expect(
        TaskRepositoryImpl.computeNextDueAt(jan31, RepeatInterval.weekly),
        DateTime.utc(2026, 2, 7, 10, 30),
      );
      expect(
        TaskRepositoryImpl.computeNextDueAt(jan31, RepeatInterval.monthly),
        DateTime.utc(2026, 2, 28, 10, 30),
      );
    });

    test('preserves exact anchor hour and minute across occurrences', () {
      final DateTime anchorLocal = DateTime(2026, 5, 10, 14, 45);
      final DateTime completedEarly = DateTime(2026, 5, 10, 9, 15);
      final DateTime next = TaskRepositoryImpl.computeNextDueAt(
        completedEarly,
        RepeatInterval.daily,
        anchor: anchorLocal,
      ).toLocal();
      expect(next.year, 2026);
      expect(next.month, 5);
      expect(next.day, 11);
      expect(next.hour, 14);
      expect(next.minute, 45);
    });
  });

  group('Recurring task completion & deletion', () {
    Map<String, dynamic> taskRow(String id, RepeatInterval interval) =>
        <String, dynamic>{
          'id': id,
          'user_id': 'u1',
          'category_id': 'c1',
          'title': 'Drink water',
          'priority': 'medium',
          'status': 'in_progress',
          'repeat_interval': interval.name,
          'created_at': '2026-12-13T10:00:00.000Z',
          'updated_at': '2026-12-13T10:00:00.000Z',
        };

    test('completing a daily/weekly/monthly task creates next pending occurrence and schedules notification', () async {
      for (final RepeatInterval interval in <RepeatInterval>[
        RepeatInterval.daily,
        RepeatInterval.weekly,
        RepeatInterval.monthly,
      ]) {
        final _FakeSupabaseClient supabase = _FakeSupabaseClient(
          <Map<String, dynamic>>[taskRow('t1', interval)],
        );
        final _FakeReminderService reminder = _FakeReminderService();
        final TaskRepositoryImpl repo = TaskRepositoryImpl(supabase, reminder);

        final Either<Failure, Task> res =
            await repo.completeTask('t1', completedDurationSeconds: 120);

        expect(res.isRight(), isTrue);
        expect(supabase.rows.length, 2);
        expect(supabase.rows[0]['status'], 'completed');
        expect(supabase.rows[0]['completed_duration_seconds'], 120);
        expect(supabase.rows[1]['status'], 'pending');
        expect(supabase.rows[1]['repeat_interval'], interval.name);
        expect(supabase.rows[1]['next_due_at'], isNotNull);
        expect(reminder.scheduled.length, 1);
        expect(reminder.scheduled.first.taskTitle, 'Drink water');
      }
    });

    test('completing a none task does not clone a new task or schedule notification', () async {
      final _FakeSupabaseClient supabase = _FakeSupabaseClient(
        <Map<String, dynamic>>[taskRow('t1', RepeatInterval.none)],
      );
      final _FakeReminderService reminder = _FakeReminderService();
      final TaskRepositoryImpl repo = TaskRepositoryImpl(supabase, reminder);

      final Either<Failure, Task> res = await repo.completeTask('t1');

      expect(res.isRight(), isTrue);
      expect(supabase.rows.length, 1);
      expect(supabase.rows[0]['status'], 'completed');
      expect(reminder.scheduled, isEmpty);
    });

    test('deleting a task cancels its scheduled notification', () async {
      final _FakeSupabaseClient supabase = _FakeSupabaseClient(
        <Map<String, dynamic>>[taskRow('t1', RepeatInterval.daily)],
      );
      final _FakeReminderService reminder = _FakeReminderService();
      final TaskRepositoryImpl repo = TaskRepositoryImpl(supabase, reminder);

      await repo.deleteTask('t1');
      expect(reminder.cancelled, <String>['t1']);
    });

    test('editing, taking, or returning a recurring task updates in-place without creating duplicates', () async {
      final DateTime futureDue = DateTime.now().toUtc().add(
            const Duration(days: 1),
          );
      final Map<String, dynamic> row = taskRow('t1', RepeatInterval.daily)
        ..['status'] = 'pending'
        ..['next_due_at'] = futureDue.toIso8601String();
      final _FakeSupabaseClient supabase =
          _FakeSupabaseClient(<Map<String, dynamic>>[row]);
      final _FakeReminderService reminder = _FakeReminderService();
      final TaskRepositoryImpl repo = TaskRepositoryImpl(supabase, reminder);

      final Task edited = Task.fromJson(row).copyWith(
        title: 'Drink 2L water',
        repeatInterval: RepeatInterval.weekly,
      );
      final Either<Failure, Task> updateRes = await repo.updateTask(edited);
      expect(updateRes.isRight(), isTrue);
      expect(supabase.rows.length, 1);
      expect(supabase.rows.first['id'], 't1');
      expect(supabase.rows.first['title'], 'Drink 2L water');
      expect(reminder.scheduled.length, 1);
      expect(reminder.scheduled.first.taskId, 't1');

      final Either<Failure, Task> takeRes = await repo.takeTask('t1');
      expect(takeRes.isRight(), isTrue);
      expect(supabase.rows.length, 1);
      expect(supabase.rows.first['status'], 'in_progress');

      final Either<Failure, Task> returnRes = await repo.returnToPool('t1');
      expect(returnRes.isRight(), isTrue);
      expect(supabase.rows.length, 1);
      expect(supabase.rows.first['status'], 'pending');
    });
  });

  group('Decide future recurring exclusion', () {
    test('SuggestionCubit skips tasks with nextDueAt in the future', () async {
      final DateTime now = DateTime.now();
      final Task futureTask = Task(
        id: 'future-1',
        userId: 'u1',
        categoryId: 'c1',
        title: 'Tomorrow habit',
        repeatInterval: RepeatInterval.daily,
        nextDueAt: now.add(const Duration(days: 1)),
        createdAt: now,
        updatedAt: now,
      );
      final Task dueTask = Task(
        id: 'due-1',
        userId: 'u1',
        categoryId: 'c1',
        title: 'Due now',
        createdAt: now,
        updatedAt: now,
      );

      final _FakeTaskRepo fakeTaskRepo = _FakeTaskRepo();
      final SuggestionCubit cubit = SuggestionCubit(
        GetRandomSuggestionUseCase(
          _FakeSuggestionRepo(<Task>[futureTask, dueTask]),
        ),
        GetActiveTaskUseCase(fakeTaskRepo),
        TakeTaskUseCase(fakeTaskRepo),
        CompleteTaskUseCase(fakeTaskRepo),
        ReturnTaskToPoolUseCase(fakeTaskRepo),
        _FakeNotificationService(),
      );

      await cubit.getRandomSuggestion(minAnimationDuration: Duration.zero);
      expect(
        cubit.state.mapOrNull(hasSuggestion: (s) => s.suggestedTask.id),
        'due-1',
      );
      await cubit.close();
    });
  });

  group('Recurring UI', () {
    testWidgets('TaskFormBody shows repeat chips and TaskDetailHeroCard shows repeat & returns badges', (WidgetTester tester) async {
      final _FakeCategoryRepo catRepo = _FakeCategoryRepo();
      final CategoryCubit catCubit = CategoryCubit(
        GetCategoriesUseCase(catRepo),
        CreateCategoryUseCase(catRepo),
        DeleteCategoryUseCase(catRepo),
        UpdateCategoryUseCase(catRepo),
      );
      RepeatInterval selected = RepeatInterval.none;
      final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
      final Task recurringTask = Task(
        id: 'r1',
        userId: 'u1',
        categoryId: 'c1',
        title: 'Stretch',
        repeatInterval: RepeatInterval.daily,
        nextDueAt: tomorrow,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<CategoryCubit>.value(
            value: catCubit,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    TaskFormBody(
                      titleController: TextEditingController(),
                      notesController: TextEditingController(),
                      linkController: TextEditingController(),
                      selectedCategoryId: null,
                      selectedPriority: TaskPriority.medium,
                      selectedDurationMinutes: null,
                      selectedRepeatInterval: selected,
                      onCategorySelected: (_) {},
                      onPrioritySelected: (_) {},
                      onDurationSelected: (_) {},
                      onRepeatIntervalSelected: (v) => selected = v,
                    ),
                    TaskDetailHeroCard(task: recurringTask, category: null),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('repeat'), findsOneWidget);
      expect(find.text('none'), findsOneWidget);
      expect(find.text('daily'), findsNWidgets(2));
      expect(find.text('weekly'), findsOneWidget);
      expect(find.text('monthly'), findsOneWidget);

      await tester.ensureVisible(find.text('weekly'));
      await tester.tap(find.text('weekly'));
      expect(selected, RepeatInterval.weekly);

      await catCubit.close();
    });

    testWidgets(
      'TaskGroupListSection hides future recurring copies after marking done',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final _InMemoryTaskRepo repo = _InMemoryTaskRepo(<Task>[
          Task(
            id: 'r-due',
            userId: 'u1',
            categoryId: 'c1',
            title: 'Water plants',
            repeatInterval: RepeatInterval.daily,
            createdAt: now,
            updatedAt: now,
          ),
          Task(
            id: 'p-stay',
            userId: 'u1',
            categoryId: 'c1',
            title: 'Stay pending',
            createdAt: now,
            updatedAt: now,
          ),
        ]);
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
            child: MaterialApp(
              theme: buildLightTheme(),
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: TaskGroupListSection(targetStatus: TaskStatus.pending),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Water plants'), findsOneWidget);
        expect(find.text('Stay pending'), findsOneWidget);

        await taskCubit.changeTaskStatus(repo.tasks.first, TaskStatus.completed);
        await tester.pumpAndSettle();

        // Future copy (nextDueAt tomorrow) must not stay in the pending list.
        expect(find.text('Water plants'), findsNothing);
        expect(find.text('Stay pending'), findsOneWidget);

        await taskCubit.close();
        await catCubit.close();
      },
    );

    testWidgets(
      'CategoryTasksPage marks task done and switches to Done tab',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final Category category = Category(
          id: 'c1',
          userId: 'u1',
          name: 'Home',
          createdAt: now,
        );
        final _InMemoryTaskRepo repo = _InMemoryTaskRepo(<Task>[
          Task(
            id: 't-cat-1',
            userId: 'u1',
            categoryId: 'c1',
            title: 'Tidy desk',
            repeatInterval: RepeatInterval.daily,
            createdAt: now,
            updatedAt: now,
          ),
        ]);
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
        await taskCubit.loadTasks();

        await tester.pumpWidget(
          BlocProvider<TaskListCubit>.value(
            value: taskCubit,
            child: MaterialApp(
              theme: buildLightTheme(),
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: CategoryTasksPage(category: category),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tidy desk'), findsOneWidget);

        await tester.tap(find.byTooltip('mark done'));
        await tester.pumpAndSettle();

        // Switched to Done tab and shows the completed task there.
        final TabBar tabBar = tester.widget<TabBar>(find.byType(TabBar));
        final TabController? controller = tabBar.controller ??
            DefaultTabController.maybeOf(
              tester.element(find.byType(TabBar)),
            );
        expect(controller?.index, 1);
        expect(find.text('Tidy desk'), findsOneWidget);

        await taskCubit.close();
      },
    );

    testWidgets(
      'CategoryTasksPage FAB opens AddTaskPage pre-selected to the category',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final Category category = Category(
          id: 'c2',
          userId: 'u1',
          name: 'Work',
          createdAt: now,
        );
        final _InMemoryTaskRepo repo = _InMemoryTaskRepo(<Task>[
          Task(
            id: 't-work-1',
            userId: 'u1',
            categoryId: 'c2',
            title: 'Send report',
            createdAt: now,
            updatedAt: now,
          ),
        ]);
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
            child: MaterialApp(
              theme: buildLightTheme(),
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: CategoryTasksPage(category: category),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('category-add-task-fab')),
        );
        await tester.pumpAndSettle();

        final AddTaskPage addPage = tester.widget<AddTaskPage>(
          find.byType(AddTaskPage),
        );
        expect(addPage.initialCategoryId, 'c2');

        await taskCubit.close();
        await catCubit.close();
      },
    );
  });
}
