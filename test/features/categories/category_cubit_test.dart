import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/update_category_use_case.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';

class _FakeCategoryRepository implements CategoryRepository {
  bool failNextGet = false;
  List<Category> items = <Category>[
    Category(
      id: 'default-work',
      userId: null,
      name: 'Work',
      color: '#52796F',
      icon: 'work',
      isDefault: true,
      createdAt: DateTime.utc(2026),
    ),
  ];

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    if (failNextGet) {
      failNextGet = false;
      return left(const NetworkFailure());
    }
    return right(items);
  }

  @override
  Future<Either<Failure, Category>> createCategory({
    required String name,
    String? color,
    String? icon,
  }) async {
    final Category created = Category(
      id: 'cat-${items.length + 1}',
      userId: 'u-1',
      name: name,
      color: color,
      icon: icon,
      createdAt: DateTime.utc(2026),
    );
    items = <Category>[...items, created];
    return right(created);
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async =>
      right(category);

  @override
  Future<Either<Failure, void>> deleteCategory(String categoryId) async =>
      right(null);
}

class _FakeAuthRepository extends Fake implements AuthRepository {
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  void emitAuth(bool value) => _controller.add(value);

  @override
  Stream<bool> get authStateChanges => _controller.stream;

  Future<void> dispose() => _controller.close();
}

void main() {
  test('Category.fromJson supports global predefined categories with null user_id',
      () {
    final Category category = Category.fromJson(<String, dynamic>{
      'id': '00000000-0000-4000-8000-000000000001',
      'user_id': null,
      'name': 'Work',
      'color': '#52796F',
      'icon': 'work',
      'is_default': true,
      'created_at': '2026-01-01T00:00:00.000Z',
    });

    expect(category.userId, isNull);
    expect(category.isDefault, isTrue);
    expect(category.name, equals('Work'));
  });

  test(
      'CategoryCubit preserves loaded categories without emitting loading on refresh or transient error',
      () async {
    final _FakeCategoryRepository repo = _FakeCategoryRepository();
    final CategoryCubit cubit = CategoryCubit(
      GetCategoriesUseCase(repo),
      CreateCategoryUseCase(repo),
      DeleteCategoryUseCase(repo),
      UpdateCategoryUseCase(repo),
    );

    await cubit.loadCategories();
    expect(
      cubit.state.mapOrNull(loaded: (s) => s.categories.length),
      equals(1),
    );

    final List<CategoryState> emitted = <CategoryState>[];
    final StreamSubscription<CategoryState> sub = cubit.stream.listen(emitted.add);

    repo.failNextGet = true;
    await cubit.loadCategories();
    await Future<void>.delayed(Duration.zero);

    expect(
      emitted.any((CategoryState s) => s.mapOrNull(loading: (_) => true) ?? false),
      isFalse,
    );
    expect(
      cubit.state.mapOrNull(loaded: (s) => s.categories.length),
      equals(1),
    );

    await sub.cancel();
    await cubit.close();
  });

  test('CategoryCubit reloads on sign-in and clears state on sign-out',
      () async {
    final _FakeCategoryRepository repo = _FakeCategoryRepository();
    final _FakeAuthRepository authRepo = _FakeAuthRepository();
    final CategoryCubit cubit = CategoryCubit(
      GetCategoriesUseCase(repo),
      CreateCategoryUseCase(repo),
      DeleteCategoryUseCase(repo),
      UpdateCategoryUseCase(repo),
      authRepo,
    );

    authRepo.emitAuth(true);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      cubit.state.mapOrNull(loaded: (s) => s.categories.first.name),
      equals('Work'),
    );

    authRepo.emitAuth(false);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(
      cubit.state.mapOrNull(initial: (_) => true),
      isTrue,
    );

    await cubit.close();
    await authRepo.dispose();
  });
}
