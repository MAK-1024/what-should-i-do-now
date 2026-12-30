import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/sign_up_result.dart';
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
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';

final UserProfile _testProfile = UserProfile(
  id: 'u-1',
  displayName: 'Alex',
  createdAt: DateTime.utc(2026),
);

class _FakeAuthRepository implements AuthRepository {
  bool needsEmailVerification = true;
  bool failOtp = false;
  bool failCurrentPassword = false;
  bool simulateDeletedUser = false;
  int localSignOutCount = 0;

  @override
  Stream<bool> get authStateChanges => const Stream<bool>.empty();

  @override
  Future<void> signOutLocal() async {
    localSignOutCount++;
  }

  @override
  Future<Either<Failure, UserProfile>> signInWithGoogle() =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, UserProfile?>> getCurrentProfile() async {
    if (simulateDeletedUser) {
      await signOutLocal();
      return right(null);
    }
    return right(_testProfile);
  }

  String? lastVerifiedPassword;
  String? lastVerifiedDisplayName;

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return right(
      SignUpResult(
        email: email,
        needsEmailVerification: needsEmailVerification,
        password: password,
        displayName: displayName,
        profile: needsEmailVerification ? null : _testProfile,
      ),
    );
  }

  @override
  Future<Either<Failure, UserProfile>> verifySignUpOtp({
    required String email,
    required String code,
    String? password,
    String? displayName,
  }) async {
    if (failOtp) {
      return left(const AuthFailure(message: 'Invalid 6-digit code'));
    }
    lastVerifiedPassword = password;
    lastVerifiedDisplayName = displayName;
    return right(_testProfile);
  }

  @override
  Future<Either<Failure, void>> resendSignUpOtp({required String email}) async =>
      right(null);

  @override
  Future<Either<Failure, UserProfile>> signInWithApple() async =>
      right(_testProfile);

  @override
  Future<Either<Failure, void>> sendPasswordResetOtp({
    required String email,
  }) async =>
      right(null);

  @override
  Future<Either<Failure, void>> verifyRecoveryOtp({
    required String email,
    required String code,
  }) async {
    if (failOtp) {
      return left(const AuthFailure(message: 'Invalid recovery code'));
    }
    return right(null);
  }

  @override
  Future<Either<Failure, UserProfile>> updateRecoveredPassword({
    required String newPassword,
  }) async =>
      right(_testProfile);

  @override
  Future<Either<Failure, UserProfile>> resetPasswordWithOtp({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    if (failOtp) {
      return left(const AuthFailure(message: 'Invalid recovery code'));
    }
    return right(_testProfile);
  }

  @override
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (failCurrentPassword) {
      return left(const AuthFailure(message: 'Invalid login credentials'));
    }
    return right(null);
  }

  @override
  Future<Either<Failure, UserProfile>> signIn({
    required String email,
    required String password,
  }) async =>
      right(_testProfile);

  @override
  Future<Either<Failure, void>> signOut() async => right(null);
}

void main() {
  late _FakeAuthRepository repo;
  late AuthCubit cubit;

  setUp(() {
    repo = _FakeAuthRepository();
    cubit = AuthCubit(
      SignInUseCase(repo),
      SignUpUseCase(repo),
      SignOutUseCase(repo),
      GetCurrentProfileUseCase(repo),
      VerifySignUpOtpUseCase(repo),
      ResendSignUpOtpUseCase(repo),
      SendPasswordResetOtpUseCase(repo),
      ResetPasswordWithOtpUseCase(repo),
      UpdatePasswordUseCase(repo),
      repo,
    );
  });

  tearDown(() => cubit.close());

  test('signUp emits awaitingEmailVerification when email OTP is required',
      () async {
    repo.needsEmailVerification = true;

    await cubit.signUp(
      email: 'alex@example.com',
      password: 'password123',
      displayName: 'Alex',
    );

    expect(
      cubit.state.mapOrNull(
        awaitingEmailVerification: (s) => (s.email, s.password, s.displayName),
      ),
      equals(('alex@example.com', 'password123', 'Alex')),
    );
  });

  test('verifySignUpOtp forwards password/displayName and emits authenticated on valid code',
      () async {
    final bool ok = await cubit.verifySignUpOtp(
      email: 'alex@example.com',
      code: '123456',
      password: 'password123',
      displayName: 'Alex',
    );
    expect(ok, isTrue);
    expect(repo.lastVerifiedPassword, equals('password123'));
    expect(repo.lastVerifiedDisplayName, equals('Alex'));
    expect(cubit.state.mapOrNull(authenticated: (s) => s.profile),
        equals(_testProfile));

    repo.failOtp = true;
    final bool fail = await cubit.verifySignUpOtp(
      email: 'alex@example.com',
      code: '000000',
    );
    expect(fail, isFalse);
    expect(cubit.state.mapOrNull(error: (s) => s.message),
        equals('Invalid 6-digit code'));
  });

  test('forgot password flow sends OTP and resets password with OTP', () async {
    final bool sent =
        await cubit.sendPasswordResetOtp(email: 'alex@example.com');
    expect(sent, isTrue);
    expect(
      cubit.state.mapOrNull(passwordResetCodeSent: (s) => s.email),
      equals('alex@example.com'),
    );

    final bool resetOk = await cubit.resetPasswordWithOtp(
      email: 'alex@example.com',
      code: '654321',
      newPassword: 'newpassword123',
    );
    expect(resetOk, isTrue);
    expect(
      cubit.state.mapOrNull(passwordResetSuccess: (s) => s.profile),
      equals(_testProfile),
    );
  });

  test(
      'two-step recovery sets isPasswordRecoveryInProgress on OTP verify and clears on password update',
      () async {
    final bool verified = await cubit.verifyRecoveryOtp(
      email: 'alex@example.com',
      code: '123456',
    );
    expect(verified, isTrue);
    expect(cubit.isPasswordRecoveryInProgress, isTrue);
    expect(
      cubit.state.mapOrNull(passwordRecoveryVerified: (_) => true),
      isTrue,
    );

    final bool updated = await cubit.updateRecoveredPassword(
      newPassword: 'newpassword123',
    );
    expect(updated, isTrue);
    expect(cubit.isPasswordRecoveryInProgress, isFalse);
    expect(
      cubit.state.mapOrNull(passwordResetSuccess: (s) => s.profile),
      equals(_testProfile),
    );
  });

  test(
      'updatePassword keeps user authenticated on success and returns failure on wrong current password',
      () async {
    await cubit.checkAuthStatus();
    expect(cubit.state.mapOrNull(authenticated: (s) => s.profile),
        equals(_testProfile));

    final List<AuthState> emitted = <AuthState>[];
    final sub = cubit.stream.listen(emitted.add);

    final ok = await cubit.updatePassword(
      currentPassword: 'old',
      newPassword: 'newpassword123',
    );
    await Future<void>.delayed(Duration.zero);
    expect(ok.isRight(), isTrue);
    expect(
      emitted.any((s) => s.mapOrNull(passwordUpdated: (_) => true) ?? false),
      isTrue,
    );
    expect(cubit.state.mapOrNull(authenticated: (s) => s.profile),
        equals(_testProfile));

    repo.failCurrentPassword = true;
    final fail = await cubit.updatePassword(
      currentPassword: 'wrong',
      newPassword: 'newpassword123',
    );
    await Future<void>.delayed(Duration.zero);
    expect(fail.isLeft(), isTrue);
    expect(
      emitted.any(
        (s) => s.mapOrNull(
              error: (e) => e.message == 'Invalid login credentials',
            ) ??
            false,
      ),
      isTrue,
    );
    await sub.cancel();
  });

  test(
      'checkAuthStatus signs out locally and emits unauthenticated when user was deleted on Supabase',
      () async {
    repo.simulateDeletedUser = true;

    await cubit.checkAuthStatus();

    expect(repo.localSignOutCount, equals(1));
    expect(
      cubit.state.mapOrNull(unauthenticated: (_) => true),
      isTrue,
    );
  });

  test('forceLocalSignOut calls signOutLocal and emits unauthenticated',
      () async {
    await cubit.forceLocalSignOut();

    expect(repo.localSignOutCount, equals(1));
    expect(
      cubit.state.mapOrNull(unauthenticated: (_) => true),
      isTrue,
    );
  });
}
