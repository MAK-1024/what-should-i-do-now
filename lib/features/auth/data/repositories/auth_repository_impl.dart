import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/config/app_config.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/auth/domain/entities/sign_up_result.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Token bundle returned by a native Google sign-in flow.
typedef GoogleTokenFetcher =
    Future<({String idToken, String? accessToken, String? displayName})?>
        Function();

/// Supabase-backed implementation of [AuthRepository].
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._supabase) : _googleTokenFetcher = null;

  @visibleForTesting
  const AuthRepositoryImpl.forTest(
    this._supabase, [
    this._googleTokenFetcher,
  ]);

  final SupabaseClient _supabase;
  final GoogleTokenFetcher? _googleTokenFetcher;
  static bool _googleInitialized = false;

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Fetches the profile row for [userId] from [SupabaseTables.profiles].
  ///
  /// Uses `.maybeSingle()` so a missing `public.profiles` row does not throw
  /// `PGRST116`; when absent, upserts a default profile row from the current
  /// auth user metadata (or returns a fallback [UserProfile]).
  Future<UserProfile> _fetchProfile(
    String userId, {
    User? authUser,
    String? googleDisplayName,
  }) async {
    final User? user = authUser ?? _supabase.auth.currentUser;
    final data = await _supabase
        .from(SupabaseTables.profiles)
        .select()
        .eq('id', userId)
        .maybeSingle();
    final String? metaAvatar = _resolveAvatarUrl(user);

    if (data != null) {
      final UserProfile parsed = UserProfile.fromJson(data);
      final String storedName = parsed.displayName.trim();
      final bool needsNameSync = _isPlaceholderName(storedName);
      final String resolvedName = needsNameSync
          ? _resolveDisplayName(user, googleDisplayName: googleDisplayName)
          : storedName;
      final String? storedAvatar = parsed.avatarUrl?.trim();
      final bool needsAvatarSync =
          (storedAvatar == null || storedAvatar.isEmpty) && metaAvatar != null;
      final String? resolvedAvatar =
          (storedAvatar != null && storedAvatar.isNotEmpty)
              ? storedAvatar
              : metaAvatar;

      if ((needsNameSync && !_isPlaceholderName(resolvedName)) ||
          needsAvatarSync) {
        try {
          await _supabase.from(SupabaseTables.profiles).upsert(
            <String, dynamic>{
              'id': userId,
              'display_name': resolvedName,
              'avatar_url': ?resolvedAvatar,
            },
            onConflict: 'id',
          );
        } catch (e) {
          debugPrint('AuthRepositoryImpl._fetchProfile upsert warning: $e');
        }
      }

      return parsed.copyWith(
        displayName: resolvedName,
        avatarUrl: resolvedAvatar,
      );
    }

    final String displayName =
        _resolveDisplayName(user, googleDisplayName: googleDisplayName);
    try {
      final Map<String, dynamic>? inserted = await _supabase
          .from(SupabaseTables.profiles)
          .upsert(
            <String, dynamic>{
              'id': userId,
              'display_name': displayName,
              'avatar_url': ?metaAvatar,
            },
            onConflict: 'id',
          )
          .select()
          .maybeSingle();
      if (inserted != null) {
        return UserProfile.fromJson(inserted);
      }
    } catch (e) {
      debugPrint('AuthRepositoryImpl._fetchProfile insert warning: $e');
    }
    return UserProfile(
      id: userId,
      displayName: displayName,
      avatarUrl: metaAvatar,
      createdAt: DateTime.tryParse(user?.createdAt ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  static bool _isPlaceholderName(String? name) {
    final String trimmed = name?.trim() ?? '';
    return trimmed.isEmpty || trimmed.toLowerCase() == 'user';
  }

  String? _resolveAvatarUrl(User? user) {
    final Map<String, dynamic>? meta = user?.userMetadata;
    final String? raw =
        (meta?['avatar_url'] ?? meta?['picture'])?.toString().trim();
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  String _resolveDisplayName(User? user, {String? googleDisplayName}) {
    final Map<String, dynamic>? meta = user?.userMetadata;
    for (final Object? candidate in <Object?>[
      meta?['full_name'],
      meta?['name'],
      meta?['display_name'],
      googleDisplayName,
    ]) {
      final String? text = candidate?.toString().trim();
      if (text != null && text.isNotEmpty && text.toLowerCase() != 'user') {
        return text;
      }
    }
    final String? email = user?.email;
    if (email != null && email.contains('@')) {
      final String localPart = email.split('@').first.trim();
      if (localPart.isNotEmpty) return localPart;
    }
    return 'User';
  }

  // ── AuthRepository ────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      await _supabase.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
      );
      return right(
        SignUpResult(
          email: email,
          needsEmailVerification: true,
          password: password,
          displayName: displayName,
        ),
      );
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> verifySignUpOtp({
    required String email,
    required String code,
    String? password,
    String? displayName,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        type: OtpType.email,
        email: email,
        token: code,
      );
      final Session? session =
          response.session ?? _supabase.auth.currentSession;
      final User? verifiedUser = response.user ?? _supabase.auth.currentUser;
      if (verifiedUser == null || session == null) {
        return left(
          const AuthFailure(
            message: 'Verification failed: no active session returned.',
          ),
        );
      }

      final String trimmedName = displayName?.trim() ?? '';
      final String trimmedPassword = password ?? '';
      User activeUser = verifiedUser;
      if (trimmedPassword.isNotEmpty || trimmedName.isNotEmpty) {
        final UserResponse updated = await _supabase.auth.updateUser(
          UserAttributes(
            password: trimmedPassword.isNotEmpty ? trimmedPassword : null,
            data: trimmedName.isNotEmpty
                ? <String, dynamic>{'display_name': trimmedName}
                : null,
          ),
        );
        activeUser = updated.user ?? verifiedUser;
      }

      final String resolvedName = trimmedName.isNotEmpty
          ? trimmedName
          : _resolveDisplayName(activeUser);
      final Map<String, dynamic>? inserted = await _supabase
          .from(SupabaseTables.profiles)
          .upsert(
            <String, dynamic>{
              'id': activeUser.id,
              'display_name': resolvedName,
            },
            onConflict: 'id',
          )
          .select()
          .maybeSingle();

      final UserProfile profile = inserted != null
          ? UserProfile.fromJson(inserted)
          : UserProfile(
              id: activeUser.id,
              displayName: resolvedName,
              createdAt: DateTime.tryParse(activeUser.createdAt) ??
                  DateTime.now().toUtc(),
            );
      return right(profile);
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> resendSignUpOtp({
    required String email,
  }) async {
    try {
      await _supabase.auth.signInWithOtp(
        email: email,
        shouldCreateUser: true,
      );
      return right(null);
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetOtp({
    required String email,
  }) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return right(null);
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> verifyRecoveryOtp({
    required String email,
    required String code,
  }) async {
    try {
      final verifyResponse = await _supabase.auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.recovery,
      );
      final Session? session =
          verifyResponse.session ?? _supabase.auth.currentSession;
      final User? user = verifyResponse.user ?? _supabase.auth.currentUser;
      if (user == null || session == null) {
        return left(
          const AuthFailure(
            message: 'Verification failed: no active recovery session.',
          ),
        );
      }
      return right(null);
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> updateRecoveredPassword({
    required String newPassword,
  }) async {
    try {
      final updateResponse = await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      final user = updateResponse.user ?? _supabase.auth.currentUser;
      if (user == null) {
        return left(
          const AuthFailure(
            message: 'Password reset failed: no active session.',
          ),
        );
      }
      final profile = await _fetchProfile(user.id, authUser: user);
      return right(profile);
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> resetPasswordWithOtp({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      final verifyResponse = await _supabase.auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.recovery,
      );
      final updateResponse = await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      final user =
          updateResponse.user ?? verifyResponse.user ?? _supabase.auth.currentUser;
      if (user == null) {
        return left(
          const AuthFailure(message: 'Password reset failed: no active session.'),
        );
      }
      final profile = await _fetchProfile(user.id);
      return right(profile);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      final email = currentUser?.email;
      if (currentUser == null || email == null || email.isEmpty) {
        return left(
          const AuthFailure(message: 'No authenticated user session found.'),
        );
      }

      // Re-authenticate to verify current password before updating.
      await _supabase.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
      await _supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return right(null);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        return left(
          const AuthFailure(message: 'Sign-in failed: no user returned.'),
        );
      }
      final profile = await _fetchProfile(response.user!.id);
      return right(profile);
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> signInWithGoogle() async {
    try {
      if (kIsWeb && _googleTokenFetcher == null) {
        await _supabase.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: Uri.base.origin,
        );
        final User? current = _supabase.auth.currentUser;
        if (current != null) {
          return right(await _safeSyncGoogleProfile(current));
        }
        return left(
          const AuthFailure(
            message: 'Google sign-in redirected.',
            errorCode: AppErrorCode.googleSignInCancelled,
          ),
        );
      }

      final ({String idToken, String? accessToken, String? displayName})?
          tokens = _googleTokenFetcher != null
              ? await _googleTokenFetcher()
              : await _authenticateNativeGoogle();
      if (tokens == null) {
        return left(
          const AuthFailure(
            message: 'Google sign-in was cancelled.',
            errorCode: AppErrorCode.googleSignInCancelled,
          ),
        );
      }

      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: tokens.idToken,
        accessToken: tokens.accessToken,
      );
      final User? user = response.user ?? _supabase.auth.currentUser;
      if (user == null) {
        return left(
          const AuthFailure(
            message: 'Could not complete Google sign-in.',
            errorCode: AppErrorCode.googleSignInFailed,
          ),
        );
      }
      return right(
        await _safeSyncGoogleProfile(
          user,
          googleDisplayName: tokens.displayName,
        ),
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return left(
          const AuthFailure(
            message: 'Google sign-in was cancelled.',
            errorCode: AppErrorCode.googleSignInCancelled,
          ),
        );
      }
      return left(
        const AuthFailure(
          message: 'Could not complete Google sign-in.',
          errorCode: AppErrorCode.googleSignInFailed,
        ),
      );
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> signInWithApple() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return left(
        const AuthFailure(
          message: 'Sign in with Apple is only available on iOS.',
          errorCode: AppErrorCode.appleSignInFailed,
        ),
      );
    }

    try {
      final String rawNonce = generateNonce();
      final String hashedNonce =
          sha256.convert(utf8.encode(rawNonce)).toString();

      final AuthorizationCredentialAppleID credential =
          await SignInWithApple.getAppleIDCredential(
        scopes: <AppleIDAuthorizationScopes>[
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      final String? idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) {
        return left(
          const AuthFailure(
            message: 'Could not complete Apple sign-in.',
            errorCode: AppErrorCode.appleSignInFailed,
          ),
        );
      }

      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: rawNonce,
      );

      final User? initialUser = response.user ?? _supabase.auth.currentUser;
      if (initialUser == null) {
        return left(
          const AuthFailure(
            message: 'Could not complete Apple sign-in.',
            errorCode: AppErrorCode.appleSignInFailed,
          ),
        );
      }
      User activeUser = initialUser;

      // Apple provides givenName / familyName on the FIRST sign-in only.
      final String appleFullName = <String?>[
        credential.givenName,
        credential.familyName,
      ]
          .whereType<String>()
          .map((String s) => s.trim())
          .where((String s) => s.isNotEmpty)
          .join(' ');

      if (appleFullName.isNotEmpty) {
        try {
          final UserResponse updated = await _supabase.auth.updateUser(
            UserAttributes(
              data: <String, dynamic>{
                'full_name': appleFullName,
                'display_name': appleFullName,
              },
            ),
          );
          activeUser = updated.user ?? activeUser;
        } catch (e) {
          debugPrint('AuthRepositoryImpl.signInWithApple metadata warning: $e');
        }
      }

      return right(
        await _safeSyncGoogleProfile(
          activeUser,
          googleDisplayName: appleFullName.isNotEmpty ? appleFullName : null,
        ),
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return left(
          const AuthFailure(
            message: 'Apple sign-in was cancelled.',
            errorCode: AppErrorCode.appleSignInCancelled,
          ),
        );
      }
      return left(
        const AuthFailure(
          message: 'Could not complete Apple sign-in.',
          errorCode: AppErrorCode.appleSignInFailed,
        ),
      );
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } on FormatException catch (e) {
      return left(handleSupabaseError(e));
    } on http.ClientException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  Future<UserProfile> _safeSyncGoogleProfile(
    User user, {
    String? googleDisplayName,
  }) async {
    try {
      return await _fetchProfile(
        user.id,
        authUser: user,
        googleDisplayName: googleDisplayName,
      );
    } catch (e) {
      debugPrint('AuthRepositoryImpl.signInWithGoogle profile sync warning: $e');
      return UserProfile(
        id: user.id,
        displayName: _resolveDisplayName(
          user,
          googleDisplayName: googleDisplayName,
        ),
        avatarUrl: _resolveAvatarUrl(user),
        createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now().toUtc(),
      );
    }
  }

  Future<({String idToken, String? accessToken, String? displayName})?>
      _authenticateNativeGoogle() async {
    final GoogleSignIn signIn = GoogleSignIn.instance;
    if (!_googleInitialized) {
      final String webClientId = AppConfig.googleWebClientId.trim();
      await signIn.initialize(
        serverClientId: webClientId.isEmpty ? null : webClientId,
      );
      _googleInitialized = true;
    }

    const List<String> scopes = <String>['email', 'profile'];
    final GoogleSignInAccount account = await signIn.authenticate(
      scopeHint: scopes,
    );
    final String? idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthFailure(
        message: 'Missing Google ID token.',
        errorCode: AppErrorCode.googleSignInFailed,
      );
    }
    final GoogleSignInClientAuthorization? authz =
        await account.authorizationClient.authorizationForScopes(scopes);
    return (
      idToken: idToken,
      accessToken: authz?.accessToken,
      displayName: account.displayName,
    );
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      if (!kIsWeb && _googleInitialized) {
        try {
          await GoogleSignIn.instance.signOut();
        } catch (_) {}
      }
      await _supabase.auth.signOut();
      return right(null);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<void> signOutLocal() async {
    try {
      await _supabase.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // Ignore if local session is already cleared.
    }
  }

  bool _isDeletedUserAuthException(AuthException e) {
    final String code = (e.code ?? '').toLowerCase();
    final String status = (e.statusCode ?? '').toLowerCase();
    final String msg = e.message.toLowerCase();
    return code == 'user_not_found' ||
        status == '404' ||
        msg.contains('user_not_found') ||
        msg.contains('user from sub claim in jwt does not exist') ||
        msg.contains('does not exist');
  }

  @override
  Future<Either<Failure, UserProfile?>> getCurrentProfile() async {
    try {
      final hasCachedSession = _supabase.auth.currentSession != null ||
          _supabase.auth.currentUser != null;
      if (!hasCachedSession) return right(null);

      final UserResponse userResponse;
      try {
        userResponse = await _supabase.auth.getUser();
      } on AuthException catch (e) {
        if (_isDeletedUserAuthException(e)) {
          await signOutLocal();
          return right(null);
        }
        return left(handleSupabaseError(e));
      }

      final User? user = userResponse.user;
      if (user == null) {
        await signOutLocal();
        return right(null);
      }

      final profile = await _fetchProfile(user.id, authUser: user);
      return right(profile);
    } on PostgrestException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Stream<bool> get authStateChanges =>
      _supabase.auth.onAuthStateChange.map((data) => data.session != null);
}
