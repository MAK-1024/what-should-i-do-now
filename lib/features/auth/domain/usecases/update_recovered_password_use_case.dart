import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Updates the user's password on an active recovery session.
@injectable
class UpdateRecoveredPasswordUseCase {
  const UpdateRecoveredPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserProfile>> call({
    required String newPassword,
  }) =>
      _repository.updateRecoveredPassword(newPassword: newPassword);
}
