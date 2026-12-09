import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Verifies the 6-digit sign-up email OTP [code] for [email].
@injectable
class VerifySignUpOtpUseCase {
  const VerifySignUpOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, UserProfile>> call({
    required String email,
    required String code,
    String? password,
    String? displayName,
  }) =>
      _repository.verifySignUpOtp(
        email: email,
        code: code,
        password: password,
        displayName: displayName,
      );
}
