import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/resend_sign_up_otp_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/reset_password_with_otp_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/send_password_reset_otp_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/update_password_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/verify_sign_up_otp_use_case.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._signInUseCase,
    this._signUpUseCase,
    this._signOutUseCase,
    this._getCurrentProfileUseCase,
    this._verifySignUpOtpUseCase,
    this._resendSignUpOtpUseCase,
    this._sendPasswordResetOtpUseCase,
    this._resetPasswordWithOtpUseCase,
    this._updatePasswordUseCase,
    this._authRepository,
  ) : super(const AuthState.initial()) {
    _authStateSubscription =
        _authRepository.authStateChanges.listen((isAuthenticated) {
      if (!isAuthenticated && !isClosed) {
        emit(const AuthState.unauthenticated());
      }
    });
  }

  final SignInUseCase _signInUseCase;
  final SignUpUseCase _signUpUseCase;
  final SignOutUseCase _signOutUseCase;
  final GetCurrentProfileUseCase _getCurrentProfileUseCase;
  final VerifySignUpOtpUseCase _verifySignUpOtpUseCase;
  final ResendSignUpOtpUseCase _resendSignUpOtpUseCase;
  final SendPasswordResetOtpUseCase _sendPasswordResetOtpUseCase;
  final ResetPasswordWithOtpUseCase _resetPasswordWithOtpUseCase;
  final UpdatePasswordUseCase _updatePasswordUseCase;
  final AuthRepository _authRepository;
  StreamSubscription<bool>? _authStateSubscription;

  Future<void> checkAuthStatus() async {
    emit(const AuthState.loading());
    final result = await _getCurrentProfileUseCase();
    if (isClosed) return;
    result.fold(
      (failure) => emit(AuthState.error(message: failure.message)),
      (profile) {
        if (profile != null) {
          emit(AuthState.authenticated(profile: profile));
        } else {
          emit(const AuthState.unauthenticated());
        }
      },
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(const AuthState.loading());
    final result = await _signInUseCase(email: email, password: password);
    if (isClosed) return;
    result.fold(
      (failure) => emit(AuthState.error(message: failure.message)),
      (profile) => emit(AuthState.authenticated(profile: profile)),
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    emit(const AuthState.loading());
    final result = await _signUpUseCase(
      email: email,
      password: password,
      displayName: displayName,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(AuthState.error(message: failure.message)),
      (signUpResult) {
        if (signUpResult.needsEmailVerification) {
          emit(
            AuthState.awaitingEmailVerification(
              email: signUpResult.email,
              password: signUpResult.password ?? password,
              displayName: signUpResult.displayName ?? displayName,
            ),
          );
        } else if (signUpResult.profile != null) {
          emit(AuthState.authenticated(profile: signUpResult.profile!));
        } else {
          emit(
            AuthState.awaitingEmailVerification(
              email: signUpResult.email,
              password: signUpResult.password ?? password,
              displayName: signUpResult.displayName ?? displayName,
            ),
          );
        }
      },
    );
  }

  Future<bool> verifySignUpOtp({
    required String email,
    required String code,
    String? password,
    String? displayName,
  }) async {
    emit(const AuthState.loading());
    final result = await _verifySignUpOtpUseCase(
      email: email,
      code: code,
      password: password,
      displayName: displayName,
    );
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(AuthState.error(message: failure.message));
        return false;
      },
      (profile) {
        emit(AuthState.authenticated(profile: profile));
        return true;
      },
    );
  }

  Future<Either<Failure, void>> resendSignUpOtp({
    required String email,
  }) =>
      _resendSignUpOtpUseCase(email: email);

  Future<bool> sendPasswordResetOtp({required String email}) async {
    emit(const AuthState.loading());
    final result = await _sendPasswordResetOtpUseCase(email: email);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(AuthState.error(message: failure.message));
        return false;
      },
      (_) {
        emit(AuthState.passwordResetCodeSent(email: email));
        return true;
      },
    );
  }

  Future<bool> resetPasswordWithOtp({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    emit(const AuthState.loading());
    final result = await _resetPasswordWithOtpUseCase(
      email: email,
      code: code,
      newPassword: newPassword,
    );
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(AuthState.error(message: failure.message));
        return false;
      },
      (profile) {
        emit(AuthState.passwordResetSuccess(profile: profile));
        return true;
      },
    );
  }

  void completePasswordReset(UserProfile profile) {
    emit(AuthState.authenticated(profile: profile));
  }

  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final UserProfile? previousProfile = state.mapOrNull(
      authenticated: (s) => s.profile,
    );
    emit(const AuthState.loading());
    final result = await _updatePasswordUseCase(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (isClosed) return result;
    result.fold(
      (failure) => emit(AuthState.error(message: failure.message)),
      (_) => emit(const AuthState.passwordUpdated()),
    );
    if (previousProfile != null) {
      emit(AuthState.authenticated(profile: previousProfile));
    }
    return result;
  }

  Future<void> signOut() async {
    emit(const AuthState.loading());
    final result = await _signOutUseCase();
    if (isClosed) return;
    result.fold(
      (failure) => emit(AuthState.error(message: failure.message)),
      (_) => emit(const AuthState.unauthenticated()),
    );
  }

  /// Clears the local session when the server user/JWT is invalid or deleted.
  Future<void> forceLocalSignOut() async {
    await _authRepository.signOutLocal();
    if (isClosed) return;
    emit(const AuthState.unauthenticated());
  }

  @override
  Future<void> close() async {
    await _authStateSubscription?.cancel();
    return super.close();
  }
}
