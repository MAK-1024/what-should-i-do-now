import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/error/supabase_error_mapper.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

void main() {
  group('SupabaseErrorMapper.map', () {
    test('maps expired or invalid OTP AuthException without leaking raw text', () {
      const String rawMessage = 'Token has expired or is invalid';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(rawMessage, code: 'otp_expired', statusCode: '403'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.invalidOrExpiredOtp);
      expect(failure.statusCode, 403);
      expect(failure.message, isNot(contains(rawMessage)));
    });

    test('maps otp_disabled AuthException to invalidOrExpiredOtp', () {
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException('Signups not allowed for otp', code: 'otp_disabled'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.invalidOrExpiredOtp);
    });

    test('maps invalid login credentials to invalidCredentials', () {
      const String rawMessage = 'Invalid login credentials';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(rawMessage, code: 'invalid_credentials'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.invalidCredentials);
      expect(failure.message, isNot(contains(rawMessage)));
    });

    test('maps already registered email to emailAlreadyInUse', () {
      const String rawMessage = 'User already registered';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(rawMessage, code: 'user_already_exists'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.emailAlreadyInUse);
      expect(failure.message, isNot(contains(rawMessage)));
    });

    test('maps weak password AuthException to weakPassword', () {
      const String rawMessage = 'Password should be at least 8 characters.';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(rawMessage, code: 'weak_password'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.weakPassword);
    });

    test('maps same password AuthException to samePassword', () {
      const String rawMessage =
          'New password should be different from the old password.';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(rawMessage, code: 'same_password'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.samePassword);
      expect(failure.message, isNot(contains('from the old password')));
    });

    test('maps rate limit AuthException to rateLimitExceeded', () {
      const String rawMessage =
          'For security purposes, you can only request this after 48 seconds.';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(
          rawMessage,
          code: 'over_email_send_rate_limit',
          statusCode: '429',
        ),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.rateLimitExceeded);
      expect(failure.statusCode, 429);
      expect(failure.message, isNot(contains('48 seconds')));
    });

    test('maps deleted/missing auth user to userNotFound', () {
      const String rawMessage = 'User from sub claim in JWT does not exist';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(
          rawMessage,
          code: 'user_not_found',
          statusCode: '404',
        ),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.userNotFound);
      expect(failure.message, isNot(contains('sub claim')));
    });

    test('maps unknown AuthException to unexpectedError without raw text', () {
      const String rawMessage = 'internal_raw_supabase_stack_detail_xyz';
      final Failure failure = SupabaseErrorMapper.map(
        const AuthException(rawMessage, code: 'unknown_code'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.errorCode, AppErrorCode.unexpectedError);
      expect(failure.message, isNot(contains(rawMessage)));
    });

    test('maps PostgrestException to ServerFailure(serverError) without raw text', () {
      const String rawMessage = 'duplicate key value violates unique constraint';
      final Failure failure = SupabaseErrorMapper.map(
        const PostgrestException(message: rawMessage, code: '23505'),
      );

      expect(failure, isA<ServerFailure>());
      expect(failure.errorCode, AppErrorCode.serverError);
      expect(failure.message, isNot(contains(rawMessage)));
    });

    test('maps StorageException to ServerFailure(serverError) without raw text', () {
      const String rawMessage = 'Bucket policy denied access';
      final Failure failure = SupabaseErrorMapper.map(
        const StorageException(rawMessage, statusCode: '403'),
      );

      expect(failure, isA<ServerFailure>());
      expect(failure.errorCode, AppErrorCode.serverError);
      expect(failure.message, isNot(contains(rawMessage)));
    });

    test('maps SocketException, TimeoutException, ClientException, and FormatException to networkOffline', () {
      for (final Object err in <Object>[
        const SocketException('Failed host lookup: xyz.supabase.co'),
        TimeoutException('Timed out'),
        http.ClientException('XMLHttpRequest error'),
        const FormatException('Unexpected character <html'),
      ]) {
        final Failure failure = SupabaseErrorMapper.map(err);
        expect(failure, isA<NetworkFailure>());
        expect(failure.errorCode, AppErrorCode.networkOffline);
        expect(failure.message, isNot(contains('<html')));
        expect(failure.message, isNot(contains('xyz.supabase.co')));
      }
    });

    test('maps generic unexpected exceptions to unexpectedError without raw text', () {
      final Failure failure = SupabaseErrorMapper.map(
        StateError('secret internal error'),
      );

      expect(failure, isA<ServerFailure>());
      expect(failure.errorCode, AppErrorCode.unexpectedError);
      expect(failure.message, isNot(contains('secret internal error')));
    });
  });

  group('FailureX.toLocalizedMessage', () {
    test('returns localized messages in EN, AR, and IT for all AppErrorCodes', () {
      const List<AppLocalizations> locales = <AppLocalizations>[
        AppLocalizations(Locale('en')),
        AppLocalizations(Locale('ar')),
        AppLocalizations(Locale('it')),
      ];

      for (final AppLocalizations l10n in locales) {
        for (final AppErrorCode code in AppErrorCode.values) {
          final Failure failure = AuthFailure(message: 'raw', errorCode: code);
          final String localized = failure.toLocalizedMessage(l10n);
          expect(localized, isNotEmpty);
          expect(localized, isNot('raw'));
        }
      }
    });

    test('localized invalidOrExpiredOtp matches friendly messages', () {
      const Failure failure = AuthFailure(
        message: 'Token has expired or is invalid',
        errorCode: AppErrorCode.invalidOrExpiredOtp,
      );

      expect(
        failure.toLocalizedMessage(const AppLocalizations(Locale('en'))),
        contains('incorrect or has expired'),
      );
      expect(
        failure.toLocalizedMessage(const AppLocalizations(Locale('ar'))),
        contains('رمز التحقق'),
      );
      expect(
        failure.toLocalizedMessage(const AppLocalizations(Locale('it'))),
        contains('codice di verifica'),
      );
    });
  });
}
