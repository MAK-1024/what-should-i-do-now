import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Sends a 6-digit password recovery OTP code to [email].
@injectable
class SendPasswordResetOtpUseCase {
  const SendPasswordResetOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call({required String email}) =>
      _repository.sendPasswordResetOtp(email: email);
}
