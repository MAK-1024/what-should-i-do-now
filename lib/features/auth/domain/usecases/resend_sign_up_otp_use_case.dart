import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Resends the 6-digit sign-up email OTP code to [email].
@injectable
class ResendSignUpOtpUseCase {
  const ResendSignUpOtpUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call({required String email}) =>
      _repository.resendSignUpOtp(email: email);
}
