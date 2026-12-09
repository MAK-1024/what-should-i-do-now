import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/auth/domain/entities/sign_up_result.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';

/// Supabase-backed implementation of [AuthRepository].
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  // ── Helpers ───────────────────────────────────────────────────────────────

  /// Fetches the profile row for [userId] from [SupabaseTables.profiles].
  ///
  /// Uses `.maybeSingle()` so a missing `public.profiles` row does not throw
  /// `PGRST116`; when absent, upserts a default profile row from the current
  /// auth user metadata (or returns a fallback [UserProfile]).
  Future<UserProfile> _fetchProfile(String userId, {User? authUser}) async {
    final User? user = authUser ?? _supabase.auth.currentUser;
    final data = await _supabase
        .from(SupabaseTables.profiles)
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data != null) {
      final UserProfile parsed = UserProfile.fromJson(data);
      final String resolvedName = parsed.displayName.trim().isNotEmpty
          ? parsed.displayName
          : _resolveDisplayName(user);
      final String? metaAvatar =
          user?.userMetadata?['avatar_url']?.toString().trim();
      final String? resolvedAvatar =
          (parsed.avatarUrl != null && parsed.avatarUrl!.trim().isNotEmpty)
              ? parsed.avatarUrl
              : (metaAvatar != null && metaAvatar.isNotEmpty
                  ? metaAvatar
                  : null);
      return parsed.copyWith(
        displayName: resolvedName,
        avatarUrl: resolvedAvatar,
      );
    }

    final String displayName = _resolveDisplayName(user);
    final String? metaAvatar =
        user?.userMetadata?['avatar_url']?.toString().trim();
    final String? avatarUrl =
        metaAvatar != null && metaAvatar.isNotEmpty ? metaAvatar : null;
    try {
      final Map<String, dynamic>? inserted = await _supabase
          .from(SupabaseTables.profiles)
          .upsert(
            <String, dynamic>{
              'id': userId,
              'display_name': displayName,
              'avatar_url': ?avatarUrl,
            },
            onConflict: 'id',
          )
          .select()
          .maybeSingle();
      if (inserted != null) {
        return UserProfile.fromJson(inserted);
      }
    } catch (_) {}
    return UserProfile(
      id: userId,
      displayName: displayName,
      avatarUrl: avatarUrl,
      createdAt: DateTime.tryParse(user?.createdAt ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  String _resolveDisplayName(User? user) {
    final Map<String, dynamic>? meta = user?.userMetadata;
    final String? metaName =
        (meta?['display_name'] ?? meta?['full_name'])?.toString().trim();
    if (metaName != null && metaName.isNotEmpty) {
      return metaName;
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
  Future<Either<Failure, void>> signOut() async {
    try {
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
