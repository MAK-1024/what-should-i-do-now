import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated({required UserProfile profile}) =
      _Authenticated;
  const factory AuthState.awaitingEmailVerification({
    required String email,
    @Default('') String password,
    @Default('') String displayName,
  }) = _AwaitingEmailVerification;
  const factory AuthState.passwordResetCodeSent({required String email}) =
      _PasswordResetCodeSent;
  const factory AuthState.passwordRecoveryVerified() =
      _PasswordRecoveryVerified;
  const factory AuthState.passwordResetSuccess({
    required UserProfile profile,
  }) = _PasswordResetSuccess;
  const factory AuthState.passwordUpdated() = _PasswordUpdated;
  const factory AuthState.unauthenticated() = _Unauthenticated;
  const factory AuthState.error({
    required String message,
    AppErrorCode? errorCode,
  }) = _Error;
}
