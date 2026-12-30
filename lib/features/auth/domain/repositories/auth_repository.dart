import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/sign_up_result.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';

/// Contract for all authentication operations.
///
/// Implementations live in `features/auth/data/repositories/`.
/// No Supabase or UI imports are permitted in this file.
abstract interface class AuthRepository {
  /// Creates a new account and returns a [SignUpResult].
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    required String displayName,
  });

  /// Verifies the 6-digit sign-up OTP [code] sent to [email], then finalizes
  /// the account with [password] and [displayName].
  Future<Either<Failure, UserProfile>> verifySignUpOtp({
    required String email,
    required String code,
    String? password,
    String? displayName,
  });

  /// Resends the 6-digit sign-up OTP code to [email].
  Future<Either<Failure, void>> resendSignUpOtp({
    required String email,
  });

  /// Sends a 6-digit password recovery OTP code to [email].
  Future<Either<Failure, void>> sendPasswordResetOtp({
    required String email,
  });

  /// Verifies the 6-digit recovery OTP [code] for [email] and establishes a
  /// temporary recovery session so the user can set a new password.
  Future<Either<Failure, void>> verifyRecoveryOtp({
    required String email,
    required String code,
  });

  /// Updates the password to [newPassword] on the active recovery session and
  /// returns the user's [UserProfile].
  Future<Either<Failure, UserProfile>> updateRecoveredPassword({
    required String newPassword,
  });

  /// Verifies the 6-digit recovery OTP [code] for [email] and immediately
  /// updates the password to [newPassword].
  Future<Either<Failure, UserProfile>> resetPasswordWithOtp({
    required String email,
    required String code,
    required String newPassword,
  });

  /// Re-authenticates the currently logged-in user with [currentPassword] and
  /// updates their password to [newPassword].
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Signs in with email and password, returning the user's [UserProfile].
  Future<Either<Failure, UserProfile>> signIn({
    required String email,
    required String password,
  });

  /// Signs in with Google (OAuth on Web, native GoogleSignIn + ID token on mobile).
  Future<Either<Failure, UserProfile>> signInWithGoogle();

  /// Signs in with Apple (native Sign in with Apple + ID token on iOS).
  Future<Either<Failure, UserProfile>> signInWithApple();

  /// Signs the current user out.
  Future<Either<Failure, void>> signOut();

  /// Clears the cached local session (`SignOutScope.local`) without requiring
  /// a server round-trip (used when the remote user/JWT is no longer valid).
  Future<void> signOutLocal();

  /// Returns the [UserProfile] for the currently authenticated user,
  /// or `null` when no session is active.
  Future<Either<Failure, UserProfile?>> getCurrentProfile();

  /// Emits `true` when a valid session exists, `false` on sign-out.
  Stream<bool> get authStateChanges;
}
