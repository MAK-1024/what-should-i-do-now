import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/focus/data/focus_session_store.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';
import 'package:wsidappp/features/stats/domain/usecases/calculate_streak_and_stats_use_case.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_state.dart';
import 'package:wsidappp/features/stats/presentation/pages/streak_calendar_page.dart';
import 'package:wsidappp/features/stats/presentation/pages/streak_stats_page.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

class _FakeTaskRepo implements TaskRepository {
  _FakeTaskRepo(this.tasks);

  final List<Task> tasks;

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
  Future<Either<Failure, Task>> takeTask(String taskId) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Task>> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, Task>> returnToPool(String taskId) =>
      throw UnimplementedError();
}

class _FakeCategoryRepo implements CategoryRepository {
  _FakeCategoryRepo(this.categories);

  final List<Category> categories;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async =>
      right(categories);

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
  const CalculateStreakAndStatsUseCase calculator =
      CalculateStreakAndStatsUseCase();

  final DateTime wednesday = DateTime(2026, 12, 9, 14, 0);

  Task makeCompletedTask({
    required String id,
    required DateTime completedAt,
    String categoryId = 'cat-work',
    int? estimatedDuration,
    int? completedDurationSeconds,
  }) {
    return Task(
      id: id,
      userId: 'u1',
      categoryId: categoryId,
      title: 'Task $id',
      status: TaskStatus.completed,
      estimatedDuration: estimatedDuration,
      completedDurationSeconds: completedDurationSeconds,
      completedAt: completedAt,
      createdAt: completedAt.subtract(const Duration(days: 1)),
      updatedAt: completedAt,
    );
  }

  final List<Category> categories = <Category>[
    Category(
      id: 'cat-work',
      name: 'Work',
      color: '#52796F',
      icon: 'work',
      createdAt: DateTime(2026, 1, 1),
    ),
    Category(
      id: 'cat-home',
      name: 'Home',
      color: '#E9C46A',
      icon: 'home',
      createdAt: DateTime(2026, 1, 1),
    ),
  ];

  group('CalculateStreakAndStatsUseCase', () {
    test('keeps streak alive if today has no activity yet when yesterday was active', () {
      final StreakStats stats = calculator(
        now: wednesday,
        categories: categories,
        tasks: <Task>[
          makeCompletedTask(
            id: 't1',
            completedAt: DateTime(2026, 12, 8, 10),
          ),
          makeCompletedTask(
            id: 't2',
            completedAt: DateTime(2026, 12, 7, 10),
          ),
        ],
        focusSessions: const <FocusSessionRecord>[],
      );

      expect(stats.currentStreak, 2);
      expect(stats.longestStreak, 2);
      // Monday (Dec 7) & Tuesday (Dec 8) active, Wednesday (Dec 9) not yet.
      expect(
        stats.currentWeekActiveDays,
        <bool>[true, true, false, false, false, false, false],
      );
    });

    test('resets currentStreak to 0 after a missed day while preserving longestStreak', () {
      final StreakStats stats = calculator(
        now: wednesday,
        categories: categories,
        tasks: <Task>[
          makeCompletedTask(id: 't1', completedAt: DateTime(2026, 12, 1, 10)),
          makeCompletedTask(id: 't2', completedAt: DateTime(2026, 12, 2, 10)),
          makeCompletedTask(id: 't3', completedAt: DateTime(2026, 12, 3, 10)),
        ],
        focusSessions: const <FocusSessionRecord>[],
      );

      expect(stats.currentStreak, 0);
      expect(stats.longestStreak, 3);
    });

    test('combines tasks + focus sessions and computes weekly stats, top category, and pace', () {
      final StreakStats stats = calculator(
        now: wednesday,
        categories: categories,
        tasks: <Task>[
          makeCompletedTask(
            id: 'w1',
            completedAt: DateTime(2026, 12, 9, 9),
            categoryId: 'cat-work',
            estimatedDuration: 30,
            completedDurationSeconds: 20 * 60,
          ),
          makeCompletedTask(
            id: 'w2',
            completedAt: DateTime(2026, 12, 8, 9),
            categoryId: 'cat-work',
            estimatedDuration: 50,
            completedDurationSeconds: 40 * 60,
          ),
          makeCompletedTask(
            id: 'l1',
            completedAt: DateTime(2026, 12, 3, 9),
            categoryId: 'cat-home',
            completedDurationSeconds: 15 * 60,
          ),
        ],
        focusSessions: <FocusSessionRecord>[
          FocusSessionRecord(
            completedAt: DateTime(2026, 12, 7, 18),
            durationSeconds: 25 * 60,
          ),
        ],
      );

      expect(stats.currentStreak, 3);
      expect(stats.tasksCompletedThisWeek, 2);
      expect(stats.tasksCompletedLastWeek, 1);
      // This week: 20 + 40 + 25 = 85 mins; last week: 15 mins
      expect(stats.focusMinutesThisWeek, 85);
      expect(stats.focusMinutesLastWeek, 15);
      expect(stats.mostProductiveCategory?.id, 'cat-work');
      expect(stats.mostProductiveCategoryCount, 2);
      expect(stats.averageEstimatedMinutes, 40.0);
      expect(stats.averageActualMinutes, 30.0);
    });
  });

  group('Streak navigation & pages', () {
    testWidgets(
      'AppBar streak pill navigates to StreakCalendarPage and renders weekly + monthly calendar',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final FocusSessionStore store = FocusSessionStore.withPrefs(prefs);
        final StreakStatsCubit cubit = StreakStatsCubit(
          _FakeTaskRepo(<Task>[
            makeCompletedTask(
              id: 't1',
              completedAt: DateTime.now(),
              completedDurationSeconds: 15 * 60,
            ),
          ]),
          _FakeCategoryRepo(categories),
          store,
          calculator,
        );
        await cubit.loadStats();

        final GoRouter router = GoRouter(
          initialLocation: '/',
          routes: <RouteBase>[
            GoRoute(
              path: '/',
              builder: (_, _) => const Scaffold(
                appBar: WsidAppBar.main(title: 'Decide'),
                body: SizedBox.shrink(),
              ),
            ),
            GoRoute(
              path: RouteList.streakCalendar,
              builder: (_, _) => StreakCalendarPage(cubit: cubit),
            ),
          ],
        );

        await tester.pumpWidget(
          BlocProvider<StreakStatsCubit>.value(
            value: cubit,
            child: MaterialApp.router(
              theme: buildLightTheme(),
              localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('appbar-streak-pill')),
          findsOneWidget,
        );
        expect(find.text('1'), findsWidgets);

        await tester.tap(
          find.byKey(const ValueKey<String>('appbar-streak-pill')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(StreakCalendarPage), findsOneWidget);
        expect(find.text('1 day'), findsOneWidget);

        await cubit.close();
      },
    );

    testWidgets(
      'StreakStatsPage renders weekly stats, top category, and estimated vs actual pace',
      (WidgetTester tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final FocusSessionStore store = FocusSessionStore.withPrefs(prefs);
        final DateTime now = DateTime.now();
        final StreakStatsCubit cubit = StreakStatsCubit(
          _FakeTaskRepo(<Task>[
            makeCompletedTask(
              id: 't1',
              completedAt: now,
              categoryId: 'cat-work',
              estimatedDuration: 30,
              completedDurationSeconds: 20 * 60,
            ),
          ]),
          _FakeCategoryRepo(categories),
          store,
          calculator,
        );
        await cubit.loadStats(now: now);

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
            home: StreakStatsPage(cubit: cubit),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Streak & Statistics'), findsOneWidget);
        expect(find.text('longest streak'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('estimated vs. actual pace'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('tasks completed'), findsOneWidget);
        expect(find.text('total focus time'), findsOneWidget);
        expect(find.text('most productive category'), findsOneWidget);
        expect(find.text('Work'), findsOneWidget);
        expect(find.text('estimated vs. actual pace'), findsOneWidget);
        expect(find.text('30 mins'), findsOneWidget);
        expect(find.text('20 mins'), findsOneWidget);

        await cubit.close();
      },
    );

    test('recordCompletionOptimistically immediately marks today active and increments streak', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final FocusSessionStore store = FocusSessionStore.withPrefs(prefs);
      final StreakStatsCubit cubit = StreakStatsCubit(
        _FakeTaskRepo(const <Task>[]),
        _FakeCategoryRepo(categories),
        store,
        calculator,
      );

      await cubit.loadStats();
      expect(cubit.state, isA<StreakStatsLoaded>());
      expect((cubit.state as StreakStatsLoaded).stats.currentStreak, 0);

      final DateTime now = DateTime.now();
      cubit.recordCompletionOptimistically(completedAt: now);

      expect(cubit.state, isA<StreakStatsLoaded>());
      final StreakStats updated = (cubit.state as StreakStatsLoaded).stats;
      expect(updated.currentStreak, 1);
      expect(updated.longestStreak, 1);
      expect(
        updated.activeDates.contains(
          DateTime(now.year, now.month, now.day),
        ),
        isTrue,
      );
      expect(updated.currentWeekActiveDays[now.weekday - 1], isTrue);

      await cubit.close();
    });
  });
}
