import 'dart:async';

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
import 'package:wsidappp/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/sign_up_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/update_password_use_case.dart';
import 'package:wsidappp/features/auth/domain/usecases/verify_sign_up_otp_use_case.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/pages/auth_page.dart';
import 'package:wsidappp/features/auth/presentation/pages/email_otp_verification_page.dart';
import 'package:wsidappp/features/auth/presentation/pages/forgot_password_otp_page.dart';
import 'package:wsidappp/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:wsidappp/features/auth/presentation/pages/reset_new_password_page.dart';
import 'package:wsidappp/features/profile/presentation/pages/change_password_page.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';

final UserProfile _profile = UserProfile(
  id: 'u-1',
  displayName: 'Alex',
  createdAt: DateTime.utc(2026),
);

class _FakeAuthRepository extends Fake implements AuthRepository {
  String? verifiedCode;
  String? verifiedPassword;
  String? verifiedDisplayName;
  String? resetCode;
  String? updatedPassword;
  bool failCurrentPassword = false;

  @override
  Stream<bool> get authStateChanges => const Stream<bool>.empty();

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async =>
      right(SignUpResult(email: email, needsEmailVerification: true));

  @override
  Future<Either<Failure, UserProfile>> verifySignUpOtp({
    required String email,
    required String code,
    String? password,
    String? displayName,
  }) async {
    verifiedCode = code;
    verifiedPassword = password;
    verifiedDisplayName = displayName;
    return right(_profile);
  }

  @override
  Future<Either<Failure, void>> resendSignUpOtp({required String email}) async =>
      right(null);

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
    resetCode = code;
    return right(null);
  }

  @override
  Future<Either<Failure, UserProfile>> updateRecoveredPassword({
    required String newPassword,
  }) async {
    updatedPassword = newPassword;
    return right(_profile);
  }

  @override
  Future<Either<Failure, UserProfile>> resetPasswordWithOtp({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    resetCode = code;
    updatedPassword = newPassword;
    return right(_profile);
  }

  @override
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (failCurrentPassword) {
      return left(const AuthFailure(message: 'Wrong current password'));
    }
    updatedPassword = newPassword;
    return right(null);
  }
}

void main() {
  AuthCubit makeCubit(_FakeAuthRepository repo) {
    return AuthCubit(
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
  }

  Widget wrap(AuthCubit cubit, Widget child) {
    return BlocProvider<AuthCubit>.value(
      value: cubit,
      child: MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  testWidgets(
      'EmailOtpVerificationPage validates incomplete OTP and verifies 6-digit code',
      (WidgetTester tester) async {
    final repo = _FakeAuthRepository();
    final cubit = makeCubit(repo);

    await tester.pumpWidget(
      wrap(cubit, const EmailOtpVerificationPage(email: 'alex@example.com')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Cooldown button starts at 60s
    expect(find.text('resend code in 60s'), findsOneWidget);

    // Tapping verify with empty code shows validation error
    await tester.tap(find.widgetWithText(WsidButton, 'verify & continue'));
    await tester.pump();
    expect(find.text('Please enter the 6-digit code'), findsOneWidget);

    // Enter 6 digits across boxes
    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byKey(ValueKey<String>('otp-box-$i')),
        '${i + 1}',
      );
    }
    await tester.pump();
    expect(repo.verifiedCode, equals('123456'));

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
  });

  testWidgets(
      'ForgotPasswordPage sends reset code and submits 6-digit OTP + new password',
      (WidgetTester tester) async {
    final repo = _FakeAuthRepository();
    final cubit = makeCubit(repo);

    await tester.pumpWidget(
      wrap(cubit, const ForgotPasswordPage(initialEmail: 'alex@example.com')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Step 1: Send code
    await tester.tap(find.widgetWithText(WsidButton, 'send code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Step 2: Reset password form visible
    expect(find.text('reset your password'), findsOneWidget);

    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byKey(ValueKey<String>('otp-box-$i')),
        '${6 - i}',
      );
    }
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'newpass123');
    await tester.enterText(fields.at(1), 'newpass123');
    await tester.pump();

    await tester.ensureVisible(
      find.widgetWithText(WsidButton, 'reset password'),
    );
    await tester.tap(find.widgetWithText(WsidButton, 'reset password'));
    await tester.pump();

    expect(repo.resetCode, equals('654321'));
    expect(repo.updatedPassword, equals('newpass123'));

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
  });

  testWidgets(
      'ChangePasswordPage validates mismatch, shows inline error on wrong current password, and updates password',
      (WidgetTester tester) async {
    final repo = _FakeAuthRepository()..failCurrentPassword = true;
    final cubit = makeCubit(repo);

    await tester.pumpWidget(wrap(cubit, const ChangePasswordPage()));
    await tester.pump();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'wrongpass');
    await tester.enterText(fields.at(1), 'newpass123');
    await tester.enterText(fields.at(2), 'mismatch');

    await tester.tap(find.widgetWithText(WsidButton, 'update password'));
    await tester.pump();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(fields.at(2), 'newpass123');
    await tester.tap(find.widgetWithText(WsidButton, 'update password'));
    await tester.pump();
    expect(find.text('Wrong current password'), findsOneWidget);

    repo.failCurrentPassword = false;
    await tester.tap(find.widgetWithText(WsidButton, 'update password'));
    await tester.pump();
    expect(repo.updatedPassword, equals('newpass123'));

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
  });

  testWidgets(
      'AuthPage enforces strict validation and isolates controllers when switching between Login and Sign-Up',
      (WidgetTester tester) async {
    final repo = _FakeAuthRepository();
    final cubit = makeCubit(repo);

    await tester.pumpWidget(wrap(cubit, const AuthPage()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Login: invalid email + short password show inline errors.
    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'not-an-email');
    await tester.enterText(loginFields.at(1), '123');
    final loginBtn = find.widgetWithText(WsidButton, 'log in');
    await tester.ensureVisible(loginBtn);
    await tester.tap(loginBtn);
    await tester.pump();
    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters'),
      findsOneWidget,
    );

    // Switch to Sign-Up: Login values do NOT bleed into Sign-Up fields.
    final switchLink = find.text('create account');
    await tester.ensureVisible(switchLink);
    await tester.tap(switchLink);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('not-an-email'), findsNothing);
    expect(find.text('123'), findsNothing);

    // Sign-Up: enforce name >= 2, valid email, password >= 8.
    final signUpFields = find.byType(TextFormField);
    await tester.enterText(signUpFields.at(0), 'A');
    await tester.enterText(signUpFields.at(1), 'bad');
    await tester.enterText(signUpFields.at(2), '1234567');
    final signUpBtn = find.widgetWithText(WsidButton, 'create account').first;
    await tester.ensureVisible(signUpBtn);
    await tester.tap(signUpBtn);
    await tester.pump();

    expect(find.text('Name must be at least 2 characters.'), findsOneWidget);
    expect(find.text('Please enter a valid email address'), findsOneWidget);
    expect(
      find.text('Password must be at least 8 characters'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
  });

  testWidgets(
      'Two-step ForgotPasswordOtpPage verifies OTP first, then navigates to ResetNewPasswordPage',
      (WidgetTester tester) async {
    final repo = _FakeAuthRepository();
    final cubit = makeCubit(repo);

    await tester.pumpWidget(
      wrap(
        cubit,
        const ForgotPasswordOtpPage(initialEmail: 'alex@example.com'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Step 1a: Send code
    await tester.tap(find.widgetWithText(WsidButton, 'send code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Step 1b: Enter 6-digit OTP and verify
    for (int i = 0; i < 6; i++) {
      await tester.enterText(
        find.byKey(ValueKey<String>('otp-box-$i')),
        '${i + 1}',
      );
    }
    await tester.tap(find.widgetWithText(WsidButton, 'verify & continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Step 2: Separate ResetNewPasswordPage
    expect(find.byType(ResetNewPasswordPage), findsOneWidget);
    expect(repo.resetCode, equals('123456'));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'newpass123');
    await tester.enterText(fields.at(1), 'newpass123');
    final resetBtn = find.widgetWithText(WsidButton, 'reset password');
    await tester.ensureVisible(resetBtn);
    await tester.tap(resetBtn);
    await tester.pump();

    expect(repo.updatedPassword, equals('newpass123'));

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
  });

  testWidgets(
      'ChangePasswordPage Forgot Password button sends OTP and opens ForgotPasswordOtpPage',
      (WidgetTester tester) async {
    final repo = _FakeAuthRepository();
    final cubit = makeCubit(repo);

    await tester.pumpWidget(
      wrap(cubit, const ChangePasswordPage(userEmail: 'alex@example.com')),
    );
    await tester.pump();

    await tester.tap(find.text('forgot password?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ForgotPasswordOtpPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(cubit.close());
  });
}
