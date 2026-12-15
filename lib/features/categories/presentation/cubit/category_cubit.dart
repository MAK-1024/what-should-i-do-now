import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/usecases/create_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/delete_category_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/get_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/restore_default_categories_use_case.dart';
import 'package:wsidappp/features/categories/domain/usecases/update_category_use_case.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';

@injectable
class CategoryCubit extends Cubit<CategoryState> {
  CategoryCubit(
    this._getCategoriesUseCase,
    this._createCategoryUseCase,
    this._deleteCategoryUseCase, [
    this._updateCategoryUseCase,
    this._authRepository,
    this._restoreDefaultCategoriesUseCase,
  ]) : super(const CategoryState.initial()) {
    _authStateSubscription =
        _authRepository?.authStateChanges.listen((bool isAuthenticated) {
      if (isClosed) return;
      if (isAuthenticated) {
        loadCategories();
      } else {
        emit(const CategoryState.initial());
      }
    });
  }

  final GetCategoriesUseCase _getCategoriesUseCase;
  final CreateCategoryUseCase _createCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;
  final UpdateCategoryUseCase? _updateCategoryUseCase;
  final AuthRepository? _authRepository;
  final RestoreDefaultCategoriesUseCase? _restoreDefaultCategoriesUseCase;
  StreamSubscription<bool>? _authStateSubscription;

  Future<void> loadCategories() async {
    final List<Category>? existingCategories = state.mapOrNull(
      loaded: (s) => s.categories,
    );
    final Category? previousSelection = state.mapOrNull(
      loaded: (s) => s.selectedCategory,
    );
    if (existingCategories == null) {
      emit(const CategoryState.loading());
    }
    final result = await _getCategoriesUseCase();
    if (isClosed) return;
    result.fold(
      (failure) {
        if (existingCategories == null) {
          emit(CategoryState.error(message: failure.message));
        }
      },
      (categories) {
        final Category? preservedSelection = previousSelection == null
            ? null
            : categories
                .where((Category c) => c.id == previousSelection.id)
                .firstOrNull;
        emit(
          CategoryState.loaded(
            categories: categories,
            selectedCategory: preservedSelection,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _authStateSubscription?.cancel();
    return super.close();
  }

  void selectCategory(Category? category) {
    state.mapOrNull(
      loaded: (loadedState) {
        emit(loadedState.copyWith(selectedCategory: category));
      },
    );
  }

  Future<void> createCategory({
    required String name,
    String? color,
    String? icon,
  }) async {
    emit(const CategoryState.loading());
    final result = await _createCategoryUseCase(
      name: name,
      color: color,
      icon: icon,
    );
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(CategoryState.error(message: failure.message)),
      (_) async => loadCategories(),
    );
  }

  Future<void> updateCategory(Category category) async {
    final updateUseCase = _updateCategoryUseCase;
    if (updateUseCase == null) return;
    emit(const CategoryState.loading());
    final result = await updateUseCase(category);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(CategoryState.error(message: failure.message)),
      (_) async => loadCategories(),
    );
  }

  Future<void> deleteCategory(String categoryId) async {
    emit(const CategoryState.loading());
    final result = await _deleteCategoryUseCase(categoryId);
    if (isClosed) return;
    await result.fold(
      (failure) async => emit(CategoryState.error(message: failure.message)),
      (_) async => loadCategories(),
    );
  }

  Future<void> restoreDefaultCategories() async {
    final restoreUseCase = _restoreDefaultCategoriesUseCase;
    if (restoreUseCase == null) return;
    final List<Category>? existingCategories = state.mapOrNull(
      loaded: (s) => s.categories,
    );
    final Category? previousSelection = state.mapOrNull(
      loaded: (s) => s.selectedCategory,
    );
    if (existingCategories == null) {
      emit(const CategoryState.loading());
    }
    final result = await restoreUseCase();
    if (isClosed) return;
    result.fold(
      (failure) => emit(CategoryState.error(message: failure.message)),
      (categories) {
        final Category? preservedSelection = previousSelection == null
            ? null
            : categories
                .where((Category c) => c.id == previousSelection.id)
                .firstOrNull;
        emit(
          CategoryState.loaded(
            categories: categories,
            selectedCategory: preservedSelection,
          ),
        );
      },
    );
  }
}
