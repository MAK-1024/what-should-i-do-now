import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Re-authenticates the current user with [currentPassword] and updates to
/// [newPassword].
@injectable
class UpdatePasswordUseCase {
  const UpdatePasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call({
    required String currentPassword,
    required String newPassword,
  }) =>
      _repository.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
}
