import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

/// Centralized mapper that converts Supabase (`AuthException`,
/// `PostgrestException`, `StorageException`), HTTP, network, and unexpected
/// exceptions into typed [Failure] objects with semantic [AppErrorCode]s—never
/// exposing raw server strings to the UI.
abstract final class SupabaseErrorMapper {
  static Failure map(Object error) {
    if (kDebugMode) {
      debugPrint('SupabaseErrorMapper: $error');
    }

    if (Failure.isNetworkError(error) ||
        error is http.ClientException ||
        error is FormatException) {
      return const NetworkFailure(
        message: 'Unable to connect. Please check your internet connection.',
        errorCode: AppErrorCode.networkOffline,
      );
    }

    if (error is AuthException) {
      return _mapAuthException(error);
    }

    if (error is PostgrestException) {
      return ServerFailure(
        message: 'Something went wrong while syncing your data.',
        statusCode: int.tryParse(error.code ?? ''),
        errorCode: AppErrorCode.serverError,
      );
    }

    if (error is StorageException) {
      return ServerFailure(
        message: 'Unable to upload or access file storage right now.',
        statusCode: int.tryParse(error.statusCode ?? ''),
        errorCode: AppErrorCode.serverError,
      );
    }

    return const ServerFailure(
      message: 'Something went wrong. Please try again.',
      errorCode: AppErrorCode.unexpectedError,
    );
  }

  static AuthFailure _mapAuthException(AuthException error) {
    final String code = (error.code ?? '').toLowerCase();
    final String status = (error.statusCode ?? '').toLowerCase();
    final String msg = error.message.toLowerCase();
    final int? statusCode = int.tryParse(error.statusCode ?? '');

    if (code == 'otp_expired' ||
        code == 'otp_disabled' ||
        msg.contains('token has expired or is invalid') ||
        msg.contains('invalid otp') ||
        (msg.contains('token') && msg.contains('expired'))) {
      return AuthFailure(
        message:
            'That verification code is incorrect or has expired. Please request a new code and try again.',
        statusCode: statusCode,
        errorCode: AppErrorCode.invalidOrExpiredOtp,
      );
    }

    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials')) {
      return AuthFailure(
        message:
            'Incorrect email or password. Please check your details and try again.',
        statusCode: statusCode,
        errorCode: AppErrorCode.invalidCredentials,
      );
    }

    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        msg.contains('user already registered') ||
        msg.contains('already been registered')) {
      return AuthFailure(
        message: 'An account with this email already exists.',
        statusCode: statusCode,
        errorCode: AppErrorCode.emailAlreadyInUse,
      );
    }

    if (code == 'weak_password' ||
        msg.contains('password should be at least') ||
        msg.contains('password is too weak')) {
      return AuthFailure(
        message: 'Password must be at least 8 characters long.',
        statusCode: statusCode,
        errorCode: AppErrorCode.weakPassword,
      );
    }

    if (code == 'same_password' ||
        msg.contains('new password should be different from the old password')) {
      return AuthFailure(
        message:
            'New password should be different from your current password.',
        statusCode: statusCode,
        errorCode: AppErrorCode.samePassword,
      );
    }

    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        status == '429' ||
        msg.contains('email rate limit exceeded') ||
        msg.contains('for security purposes, you can only request this after')) {
      return AuthFailure(
        message: 'Too many requests. Please wait a moment before trying again.',
        statusCode: statusCode,
        errorCode: AppErrorCode.rateLimitExceeded,
      );
    }

    if (code == 'user_not_found' ||
        status == '404' ||
        msg.contains('user_not_found') ||
        msg.contains('user from sub claim in jwt does not exist')) {
      return AuthFailure(
        message: 'Your session is no longer valid. Please sign in again.',
        statusCode: statusCode,
        errorCode: AppErrorCode.userNotFound,
      );
    }

    return AuthFailure(
      message: 'Something went wrong. Please try again.',
      statusCode: statusCode,
      errorCode: AppErrorCode.unexpectedError,
    );
  }
}

/// Maps [AppErrorCode] values to localized user-facing copy.
extension AppErrorCodeX on AppErrorCode {
  String toLocalizedMessage(AppLocalizations l10n) => switch (this) {
        AppErrorCode.invalidOrExpiredOtp => l10n.errorInvalidOrExpiredOtp,
        AppErrorCode.invalidCredentials => l10n.errorInvalidCredentials,
        AppErrorCode.emailAlreadyInUse => l10n.errorEmailAlreadyInUse,
        AppErrorCode.weakPassword => l10n.errorWeakPassword,
        AppErrorCode.samePassword => l10n.errorSamePassword,
        AppErrorCode.rateLimitExceeded => l10n.errorRateLimitExceeded,
        AppErrorCode.userNotFound => l10n.errorUserNotFound,
        AppErrorCode.networkOffline => l10n.errorNetworkOffline,
        AppErrorCode.serverError => l10n.errorServer,
        AppErrorCode.unexpectedError => l10n.errorUnexpected,
        AppErrorCode.googleSignInCancelled => l10n.googleSignInCancelled,
        AppErrorCode.googleSignInFailed => l10n.googleSignInFailed,
        AppErrorCode.appleSignInCancelled => l10n.appleSignInCancelled,
        AppErrorCode.appleSignInFailed => l10n.appleSignInFailed,
      };
}

/// Resolves a [Failure] into a localized user-facing message.
extension FailureX on Failure {
  String toLocalizedMessage(AppLocalizations l10n) =>
      errorCode?.toLocalizedMessage(l10n) ?? message;
}
