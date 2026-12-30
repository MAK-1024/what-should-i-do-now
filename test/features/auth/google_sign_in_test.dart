import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/domain/entities/sign_up_result.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/resend_sign_up_otp_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/reset_password_with_otp_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/send_password_reset_otp_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_in_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/update_password_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/verify_sign_up_otp_use_case.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';
import 'package:wsidappp/features/auth/presentation/pages/auth_page.dart';
import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart';
import 'package:wsidappp/features/profile/domain/usecases/delete_account_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/update_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/upload_avatar_use_case.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/pages/edit_profile_page.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({required this.googleResult});

  Either<Failure, UserProfile> googleResult;
  int googleCalls = 0;

  @override
  Stream<bool> get authStateChanges => const Stream<bool>.empty();

  @override
  Future<Either<Failure, UserProfile>> signInWithGoogle() async {
    googleCalls++;
    return googleResult;
  }

  @override
  Future<Either<Failure, UserProfile?>> getCurrentProfile() async =>
      right(null);

  @override
  Future<Either<Failure, void>> resendSignUpOtp({required String email}) async =>
      right(null);

  @override
  Future<Either<Failure, UserProfile>> resetPasswordWithOtp({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> sendPasswordResetOtp({
    required String email,
  }) async =>
      right(null);

  @override
  Future<Either<Failure, UserProfile>> signIn({
    required String email,
    required String password,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> signOut() async => right(null);

  @override
  Future<Either<Failure, UserProfile>> signInWithApple() =>
      throw UnimplementedError();

  @override
  Future<void> signOutLocal() async {}

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async =>
      right(null);

  @override
  Future<Either<Failure, UserProfile>> updateRecoveredPassword({
    required String newPassword,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> verifyRecoveryOtp({
    required String email,
    required String code,
  }) async =>
      right(null);

  @override
  Future<Either<Failure, UserProfile>> verifySignUpOtp({
    required String email,
    required String code,
    String? password,
    String? displayName,
  }) =>
      throw UnimplementedError();
}

class _FakeProfileRepo implements ProfileRepository {
  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    String? displayName,
    String? avatarUrl,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, String>> uploadAvatar(Uint8List bytes) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deleteAccount() => throw UnimplementedError();
}

void main() {
  final UserProfile googleUser = UserProfile(
    id: 'google-uid',
    displayName: 'Google User',
    avatarUrl: 'https://example.com/avatar.png',
    createdAt: DateTime.utc(2026, 12, 13),
  );

  AuthCubit buildCubit(_FakeAuthRepository repo) => AuthCubit(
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
        null,
        null,
        SignInWithGoogleUseCase(repo),
      );

  group('AuthCubit.signInWithGoogle', () {
    test('emits authenticated with UserProfile on success', () async {
      final _FakeAuthRepository repo = _FakeAuthRepository(
        googleResult: right(googleUser),
      );
      final AuthCubit cubit = buildCubit(repo);

      await cubit.signInWithGoogle();
      expect(repo.googleCalls, 1);
      expect(cubit.state, AuthState.authenticated(profile: googleUser));

      await cubit.close();
    });

    test('emits unauthenticated silently when user cancels Google picker', () async {
      final _FakeAuthRepository repo = _FakeAuthRepository(
        googleResult: left(
          const AuthFailure(
            message: 'Google sign-in was cancelled.',
            errorCode: AppErrorCode.googleSignInCancelled,
          ),
        ),
      );
      final AuthCubit cubit = buildCubit(repo);

      await cubit.signInWithGoogle();
      expect(cubit.state, const AuthState.unauthenticated());

      await cubit.close();
    });
  });

  group('Google Sign-In UI', () {
    testWidgets('AuthPage shows Continue with Google button and triggers signInWithGoogle', (WidgetTester tester) async {
      final _FakeAuthRepository repo = _FakeAuthRepository(
        googleResult: right(googleUser),
      );
      final AuthCubit cubit = buildCubit(repo);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<AuthCubit>.value(
            value: cubit,
            child: const AuthPage(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final Finder googleBtn =
          find.byKey(const ValueKey<String>('auth-google-btn'));
      expect(googleBtn, findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('or'), findsOneWidget);

      await tester.ensureVisible(googleBtn);
      await tester.tap(googleBtn);
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.googleCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(cubit.close());
    });

    testWidgets('EditProfilePage hides Change Password for Google-only users', (WidgetTester tester) async {
      final _FakeAuthRepository authRepo = _FakeAuthRepository(
        googleResult: right(googleUser),
      );
      final _FakeProfileRepo profileRepo = _FakeProfileRepo();
      final ProfileCubit profileCubit = ProfileCubit(
        GetCurrentProfileUseCase(authRepo),
        UpdateProfileUseCase(profileRepo),
        DeleteAccountUseCase(profileRepo),
        UploadAvatarUseCase(profileRepo),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<ProfileCubit>.value(
            value: profileCubit,
            child: EditProfilePage(
              profile: googleUser,
              showPasswordSection: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('change password'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      unawaited(profileCubit.close());
    });
  });
}
