import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/delete_account_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/update_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/upload_avatar_use_case.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_state.dart';

@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._getCurrentProfileUseCase,
    this._updateProfileUseCase,
    this._deleteAccountUseCase, [
    this._uploadAvatarUseCase,
  ]) : super(const ProfileState.initial());

  final GetCurrentProfileUseCase _getCurrentProfileUseCase;
  final UpdateProfileUseCase _updateProfileUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;
  final UploadAvatarUseCase? _uploadAvatarUseCase;

  Future<void> loadProfile() async {
    emit(const ProfileState.loading());
    final Either<Failure, UserProfile?> result =
        await _getCurrentProfileUseCase();
    if (isClosed) return;
    result.fold(
      (Failure failure) => emit(
        ProfileState.error(
          message: failure.message,
          errorCode: failure.errorCode,
        ),
      ),
      (UserProfile? profile) => emit(
        profile != null
            ? ProfileState.loaded(profile: profile)
            : const ProfileState.error(message: 'No profile found.'),
      ),
    );
  }

  Future<bool> updateDisplayName(
    String displayName, {
    String? avatarUrl,
  }) async {
    final UserProfile? current = _currentProfile;
    if (current == null) return false;

    emit(ProfileState.loaded(profile: current, isSaving: true));
    final Either<Failure, UserProfile> result = await _updateProfileUseCase(
      displayName: displayName,
      avatarUrl: avatarUrl,
    );
    if (isClosed) return false;
    return result.fold(
      (Failure failure) {
        _emitActionError(current, failure.message, failure.errorCode);
        return false;
      },
      (UserProfile updated) {
        emit(ProfileState.loaded(profile: updated));
        return true;
      },
    );
  }

  Future<String?> uploadAvatar(Uint8List bytes) async {
    final UploadAvatarUseCase? useCase = _uploadAvatarUseCase;
    final UserProfile? current = _currentProfile;
    if (useCase == null || current == null) return null;

    emit(ProfileState.loaded(profile: current, isSaving: true));
    final Either<Failure, String> result = await useCase(bytes);
    if (isClosed) return null;
    return result.fold(
      (Failure failure) {
        _emitActionError(current, failure.message, failure.errorCode);
        return null;
      },
      (String url) {
        emit(ProfileState.loaded(profile: current.copyWith(avatarUrl: url)));
        return url;
      },
    );
  }

  Future<void> deleteAccount() async {
    final UserProfile? current = _currentProfile;
    if (current == null) return;

    emit(ProfileState.loaded(profile: current, isSaving: true));
    final Either<Failure, void> result = await _deleteAccountUseCase();
    if (isClosed) return;
    result.fold(
      (Failure failure) =>
          _emitActionError(current, failure.message, failure.errorCode),
      (_) {},
    );
  }

  UserProfile? get _currentProfile => state.maybeWhen(
        loaded: (UserProfile profile, _, _, _) => profile,
        orElse: () => null,
      );

  void _emitActionError(
    UserProfile profile,
    String message, [
    AppErrorCode? errorCode,
  ]) {
    if (isClosed) return;
    emit(
      ProfileState.loaded(
        profile: profile,
        actionError: message,
        actionErrorCode: errorCode,
      ),
    );
    emit(ProfileState.loaded(profile: profile));
  }
}
