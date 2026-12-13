import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Task;
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/suggestion/domain/repositories/suggestion_repository.dart';
import 'package:wsidappp/features/suggestion/domain/usecases/get_random_suggestion_use_case.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_cubit.dart';
import 'package:wsidappp/features/suggestion/presentation/cubit/suggestion_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/domain/repositories/task_repository.dart';
import 'package:wsidappp/features/tasks/domain/usecases/complete_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/get_active_task_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/return_task_to_pool_use_case.dart';
import 'package:wsidappp/features/tasks/domain/usecases/take_task_use_case.dart';

class _FakeSuggestionRepository implements SuggestionRepository {
  _FakeSuggestionRepository(this.pool);

  List<Task> pool;
  String? lastCategoryId;
  List<String> lastExcludedIds = const <String>[];

  @override
  Future<Either<Failure, Task?>> getRandomSuggestion({
    String? categoryId,
    List<String> excludeTaskIds = const <String>[],
  }) async {
    lastCategoryId = categoryId;
    lastExcludedIds = List<String>.of(excludeTaskIds);

    final List<Task> eligible = pool.where((Task task) {
      if (task.status != TaskStatus.pending) return false;
      if (categoryId != null && task.categoryId != categoryId) return false;
      if (excludeTaskIds.contains(task.id)) return false;
      return true;
    }).toList(growable: false);

    if (eligible.isEmpty) return right(null);
    return right(eligible.first);
  }
}

class _FakeTaskRepository extends Fake implements TaskRepository {
  @override
  Future<Either<Failure, Task?>> getActiveTask() async => right(null);

  @override
  Future<Either<Failure, Task>> takeTask(String taskId) async =>
      right(_taskWork1.copyWith(id: taskId, status: TaskStatus.inProgress));

  @override
  Future<Either<Failure, Task>> completeTask(
    String taskId, {
    int? completedDurationSeconds,
  }) async =>
      right(_taskWork1.copyWith(id: taskId, status: TaskStatus.completed));

  @override
  Future<Either<Failure, Task>> returnToPool(String taskId) async =>
      right(_taskWork1.copyWith(id: taskId, status: TaskStatus.pending));
}

class _FakeNotificationService extends Fake implements NotificationService {
  @override
  Future<void> scheduleTaskTimer(Task task, {int? durationMinutes}) async {}

  @override
  Future<void> cancelTaskTimer() async {}

  @override
  Future<void> showTaskCompletedCelebration(Task task) async {}
}

final DateTime _now = DateTime.utc(2026);

final Category _catWork = Category(
  id: 'cat-work',
  userId: 'user-1',
  name: 'Work',
  createdAt: _now,
);

final Category _catHealth = Category(
  id: 'cat-health',
  userId: 'user-1',
  name: 'Health',
  createdAt: _now,
);

final Task _taskWork1 = Task(
  id: 'task-work-1',
  userId: 'user-1',
  categoryId: 'cat-work',
  title: 'Finish report',
  status: TaskStatus.pending,
  createdAt: _now,
  updatedAt: _now,
);

final Task _taskWork2 = Task(
  id: 'task-work-2',
  userId: 'user-1',
  categoryId: 'cat-work',
  title: 'Reply to emails',
  status: TaskStatus.pending,
  createdAt: _now,
  updatedAt: _now,
);

final Task _taskHealth1 = Task(
  id: 'task-health-1',
  userId: 'user-1',
  categoryId: 'cat-health',
  title: 'Drink water',
  status: TaskStatus.pending,
  createdAt: _now,
  updatedAt: _now,
);

void main() {
  group('GetRandomSuggestionUseCase', () {
    late _FakeSuggestionRepository repository;
    late GetRandomSuggestionUseCase useCase;

    setUp(() {
      repository = _FakeSuggestionRepository(<Task>[
        _taskWork1,
        _taskHealth1,
      ]);
      useCase = GetRandomSuggestionUseCase(repository);
    });

    test('passes null categoryId when picking across all categories', () async {
      final result = await useCase();

      expect(repository.lastCategoryId, isNull);
      expect(result.isRight(), isTrue);
      expect(result.getOrElse((_) => null), equals(_taskWork1));
    });

    test('filters to matching categoryId when specified', () async {
      final result = await useCase(categoryId: 'cat-health');

      expect(repository.lastCategoryId, equals('cat-health'));
      expect(result.isRight(), isTrue);
      expect(result.getOrElse((_) => null), equals(_taskHealth1));
    });
  });

  group('SuggestionCubit', () {
    late _FakeSuggestionRepository suggestionRepository;
    late _FakeTaskRepository taskRepository;
    late _FakeNotificationService notificationService;
    late SuggestionCubit cubit;

    setUp(() {
      suggestionRepository = _FakeSuggestionRepository(<Task>[
        _taskWork1,
        _taskWork2,
        _taskHealth1,
      ]);
      taskRepository = _FakeTaskRepository();
      notificationService = _FakeNotificationService();
      cubit = SuggestionCubit(
        GetRandomSuggestionUseCase(suggestionRepository),
        GetActiveTaskUseCase(taskRepository),
        TakeTaskUseCase(taskRepository),
        CompleteTaskUseCase(taskRepository),
        ReturnTaskToPoolUseCase(taskRepository),
        notificationService,
      )..setCategories(<Category>[_catWork, _catHealth]);
    });

    tearDown(() => cubit.close());

    test('rolling with categoryId == null picks from all eligible tasks',
        () async {
      await cubit.pickForMe(minAnimationDuration: Duration.zero);

      expect(suggestionRepository.lastCategoryId, isNull);
      final Task? suggested =
          cubit.state.mapOrNull(hasSuggestion: (s) => s.suggestedTask);
      expect(suggested, isNotNull);
    });

    test(
        'rolling with a specific categoryId only returns tasks from that category and pickAnother excludes previous',
        () async {
      cubit.selectCategory('cat-work');
      expect(cubit.state.selectedCategoryId, equals('cat-work'));

      await cubit.pickForMe(minAnimationDuration: Duration.zero);
      final Task? firstPick =
          cubit.state.mapOrNull(hasSuggestion: (s) => s.suggestedTask);
      expect(firstPick, equals(_taskWork1));

      await cubit.pickAnother(minAnimationDuration: Duration.zero);
      final Task? secondPick =
          cubit.state.mapOrNull(hasSuggestion: (s) => s.suggestedTask);
      expect(secondPick, equals(_taskWork2));
      expect(suggestionRepository.lastCategoryId, equals('cat-work'));
    });

    test(
        'selectCategory resets hasSuggestion cleanly when current suggestion does not match newly selected category',
        () async {
      cubit.selectCategory('cat-work');
      await cubit.pickForMe(minAnimationDuration: Duration.zero);
      expect(
        cubit.state.mapOrNull(hasSuggestion: (_) => true),
        isTrue,
      );

      cubit.selectCategory('cat-health');
      expect(cubit.state.selectedCategoryId, equals('cat-health'));
      expect(
        cubit.state.mapOrNull(initial: (_) => true),
        isTrue,
      );
    });

    test(
        'emits emptyForCategory when selected category has 0 pending tasks but other categories have tasks',
        () async {
      cubit.selectCategory('cat-empty');
      await cubit.pickForMe(minAnimationDuration: Duration.zero);

      final String? emptyCategoryId =
          cubit.state.mapOrNull(emptyForCategory: (e) => e.categoryId);
      expect(emptyCategoryId, equals('cat-empty'));
    });

    test('emits empty when no pending tasks exist overall', () async {
      suggestionRepository.pool = <Task>[];
      cubit.selectCategory('cat-work');
      await cubit.pickForMe(minAnimationDuration: Duration.zero);

      expect(cubit.state.mapOrNull(empty: (_) => true), isTrue);
    });

    test(
        'resetToDefault clears excludedIds and returns from empty to initial preserving categories and selectedCategoryId',
        () async {
      suggestionRepository.pool = <Task>[];
      cubit.selectCategory('cat-work');
      await cubit.pickForMe(minAnimationDuration: Duration.zero);
      expect(cubit.state.mapOrNull(empty: (_) => true), isTrue);

      cubit.resetToDefault();

      expect(cubit.state.mapOrNull(initial: (_) => true), isTrue);
      expect(cubit.state.selectedCategoryId, equals('cat-work'));
      expect(cubit.state.categories, hasLength(2));
    });
  });
}
