import 'package:fpdart/fpdart.dart';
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
    final data = await _supabase
        .from(SupabaseTables.profiles)
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data != null) {
      return UserProfile.fromJson(data);
    }

    final User? user = authUser ?? _supabase.auth.currentUser;
    final String displayName = _resolveDisplayName(user);
    try {
      final Map<String, dynamic> inserted = await _supabase
          .from(SupabaseTables.profiles)
          .upsert(
            <String, dynamic>{
              'id': userId,
              'display_name': displayName,
            },
            onConflict: 'id',
          )
          .select()
          .single();
      return UserProfile.fromJson(inserted);
    } catch (_) {
      return UserProfile(
        id: userId,
        displayName: displayName,
        createdAt: DateTime.tryParse(user?.createdAt ?? '') ??
            DateTime.now().toUtc(),
      );
    }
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
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'display_name': displayName},
      );
      if (response.user == null) {
        return left(
          const AuthFailure(message: 'Sign-up failed: no user returned.'),
        );
      }
      if (response.session == null) {
        return right(
          SignUpResult(
            email: email,
            needsEmailVerification: true,
          ),
        );
      }
      final profile = await _fetchProfile(response.user!.id);
      return right(
        SignUpResult(
          email: email,
          needsEmailVerification: false,
          profile: profile,
        ),
      );
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> verifySignUpOtp({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _supabase.auth.verifyOTP(
        email: email,
        token: code,
        type: OtpType.signup,
      );
      final user = response.user ?? _supabase.auth.currentUser;
      if (user == null) {
        return left(
          const AuthFailure(message: 'Verification failed: no user returned.'),
        );
      }
      final profile = await _fetchProfile(user.id);
      return right(profile);
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> resendSignUpOtp({
    required String email,
  }) async {
    try {
      await _supabase.auth.resend(
        type: OtpType.signup,
        email: email,
      );
      return right(null);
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
