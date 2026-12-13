import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart';

/// Supabase-backed implementation of [ProfileRepository].
@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    required String displayName,
    String? avatarUrl,
  }) async {
    try {
      final User? currentUser = _supabase.auth.currentUser;
      final String? userId = currentUser?.id;
      if (userId == null) {
        return left(const AuthFailure(message: 'No authenticated user found.'));
      }

      final String? resolvedAvatar = (avatarUrl != null && avatarUrl.isNotEmpty)
          ? avatarUrl
          : currentUser?.userMetadata?['avatar_url']?.toString().trim();

      await _supabase.auth.updateUser(
        UserAttributes(
          data: <String, dynamic>{
            'display_name': displayName,
            if (resolvedAvatar != null && resolvedAvatar.isNotEmpty)
              'avatar_url': resolvedAvatar,
          },
        ),
      );

      final Map<String, dynamic> row = <String, dynamic>{
        'id': userId,
        'display_name': displayName,
        if (resolvedAvatar != null && resolvedAvatar.isNotEmpty)
          'avatar_url': resolvedAvatar,
      };

      final Map<String, dynamic>? data = await _upsertProfile(row);
      if (data != null) {
        return right(UserProfile.fromJson(data));
      }
      return right(
        UserProfile(
          id: userId,
          displayName: displayName,
          avatarUrl: resolvedAvatar,
          createdAt: DateTime.tryParse(currentUser?.createdAt ?? '') ??
              DateTime.now().toUtc(),
        ),
      );
    } on AuthException catch (e) {
      if (_isDeletedUserAuthException(e)) {
        await _signOutLocalQuietly();
      }
      return left(handleSupabaseError(e));
    } on PostgrestException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  Future<void> _signOutLocalQuietly() async {
    try {
      await _supabase.auth.signOut(scope: SignOutScope.local);
    } catch (_) {}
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

  Future<Map<String, dynamic>?> _upsertProfile(Map<String, dynamic> row) =>
      _supabase
          .from(SupabaseTables.profiles)
          .upsert(row, onConflict: 'id')
          .select()
          .maybeSingle();

  @override
  Future<Either<Failure, String>> uploadAvatar(Uint8List bytes) async {
    try {
      final User? currentUser = _supabase.auth.currentUser;
      final String? userId = currentUser?.id;
      if (userId == null) {
        return left(const AuthFailure(message: 'No authenticated user found.'));
      }

      final String storagePath = '$userId/avatar.jpg';
      await _supabase.storage.from('avatars').uploadBinary(
            storagePath,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final String publicUrl =
          _supabase.storage.from('avatars').getPublicUrl(storagePath);
      final String cacheBustedUrl =
          '$publicUrl?v=${DateTime.now().millisecondsSinceEpoch}';

      await _supabase.auth.updateUser(
        UserAttributes(data: <String, dynamic>{'avatar_url': cacheBustedUrl}),
      );

      final String? existingName = (currentUser?.userMetadata?['display_name'] ??
              currentUser?.userMetadata?['full_name'] ??
              currentUser?.userMetadata?['name'])
          ?.toString()
          .trim();
      final Map<String, dynamic> row = <String, dynamic>{
        'id': userId,
        if (existingName != null && existingName.isNotEmpty)
          'display_name': existingName,
        'avatar_url': cacheBustedUrl,
      };
      await _upsertProfile(row);

      return right(cacheBustedUrl);
    } on AuthException catch (e) {
      if (_isDeletedUserAuthException(e)) {
        await _signOutLocalQuietly();
      }
      return left(handleSupabaseError(e));
    } on PostgrestException catch (e) {
      return left(handleSupabaseError(e));
    } on StorageException catch (e) {
      return left(ServerFailure(message: e.message));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        return left(const AuthFailure(message: 'No authenticated user found.'));
      }

      await _supabase.rpc<bool>(SupabaseTables.deleteUserAccount);

      try {
        await _supabase.auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        // Session may already be invalidated on the server following account deletion.
      }

      return right(null);
    } on PostgrestException catch (e) {
      return left(handleSupabaseError(e));
    } on AuthException catch (e) {
      return left(handleSupabaseError(e));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }
}
