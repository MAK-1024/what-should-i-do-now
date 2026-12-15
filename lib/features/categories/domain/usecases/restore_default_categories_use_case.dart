import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/domain/repositories/category_repository.dart';

/// Restores any missing starter/default categories for the current user.
@lazySingleton
class RestoreDefaultCategoriesUseCase {
  const RestoreDefaultCategoriesUseCase(this._repository);

  final CategoryRepository _repository;

  Future<Either<Failure, List<Category>>> call() =>
      _repository.restoreDefaultCategories();
}
