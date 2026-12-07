import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Verifies the 6-digit recovery OTP [code] for [email] and sets [newPassword].
@injectable
class ResetPasswordWithOtpUseCase {
  const ResetPasswordWithOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserProfile>> call({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _repository.resetPasswordWithOtp(
        email: email,
        code: code,
        newPassword: newPassword,
      );
}
