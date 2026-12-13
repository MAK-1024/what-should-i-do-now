import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Verifies a 6-digit password recovery OTP code (`OtpType.recovery`).
@injectable
class VerifyRecoveryOtpUseCase {
  const VerifyRecoveryOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call({
    required String email,
    required String code,
  }) =>
      _repository.verifyRecoveryOtp(email: email, code: code);
}
