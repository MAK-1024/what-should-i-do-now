import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart';
import 'package:wsidappp/features/profile/domain/usecases/delete_account_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/update_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/upload_avatar_use_case.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_state.dart';

final UserProfile _profile = UserProfile(
  id: 'user-1',
  displayName: 'Old Name',
  createdAt: DateTime.utc(2026),
);

class _FakeAuthRepository extends Fake implements AuthRepository {
  _FakeAuthRepository({this.completer});

  final Completer<Either<Failure, UserProfile?>>? completer;

  @override
  Future<Either<Failure, UserProfile?>> getCurrentProfile() async =>
      completer != null ? completer!.future : right(_profile);
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.failUpdate = false});

  final bool failUpdate;

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    required String displayName,
    String? avatarUrl,
  }) async =>
      failUpdate
          ? left(const ServerFailure(message: 'update failed'))
          : right(_profile.copyWith(
              displayName: displayName,
              avatarUrl: avatarUrl ?? _profile.avatarUrl,
            ));

  @override
  Future<Either<Failure, String>> uploadAvatar(Uint8List bytes) async =>
      right('https://example.supabase.co/storage/v1/object/public/avatars/user-1/avatar.jpg?v=1');

  @override
  Future<Either<Failure, void>> deleteAccount() async => right(null);
}

ProfileCubit _buildCubit({bool failUpdate = false}) {
  final _FakeProfileRepository profileRepository =
      _FakeProfileRepository(failUpdate: failUpdate);
  return ProfileCubit(
    GetCurrentProfileUseCase(_FakeAuthRepository()),
    UpdateProfileUseCase(profileRepository),
    DeleteAccountUseCase(profileRepository),
  );
}

void main() {
  group('ProfileCubit.updateDisplayName', () {
    blocTest<ProfileCubit, ProfileState>(
      'emits saving then the updated profile on success',
      build: _buildCubit,
      seed: () => ProfileState.loaded(profile: _profile),
      act: (ProfileCubit cubit) => cubit.updateDisplayName('New Name'),
      expect: () => <ProfileState>[
        ProfileState.loaded(profile: _profile, isSaving: true),
        ProfileState.loaded(
          profile: _profile.copyWith(displayName: 'New Name'),
        ),
      ],
    );

    blocTest<ProfileCubit, ProfileState>(
      'keeps the loaded profile and signals a one-shot error on failure',
      build: () => _buildCubit(failUpdate: true),
      seed: () => ProfileState.loaded(profile: _profile),
      act: (ProfileCubit cubit) => cubit.updateDisplayName('New Name'),
      expect: () => <ProfileState>[
        ProfileState.loaded(profile: _profile, isSaving: true),
        ProfileState.loaded(profile: _profile, actionError: 'update failed'),
        ProfileState.loaded(profile: _profile),
      ],
    );
  });

  group('ProfileCubit.loadProfile', () {
    test('does not emit after close when load completes late', () async {
      final completer = Completer<Either<Failure, UserProfile?>>();
      final _FakeProfileRepository profileRepository = _FakeProfileRepository();
      final ProfileCubit cubit = ProfileCubit(
        GetCurrentProfileUseCase(_FakeAuthRepository(completer: completer)),
        UpdateProfileUseCase(profileRepository),
        DeleteAccountUseCase(profileRepository),
      );

      final Future<void> loadFuture = cubit.loadProfile();
      await cubit.close();
      completer.complete(right(_profile));

      await expectLater(loadFuture, completes);
    });
  });

  group('ProfileCubit.uploadAvatar', () {
    test('updates profile.avatarUrl in state on success', () async {
      final _FakeProfileRepository profileRepository = _FakeProfileRepository();
      final ProfileCubit cubit = ProfileCubit(
        GetCurrentProfileUseCase(_FakeAuthRepository()),
        UpdateProfileUseCase(profileRepository),
        DeleteAccountUseCase(profileRepository),
        UploadAvatarUseCase(profileRepository),
      );
      await cubit.loadProfile();

      final String? url = await cubit.uploadAvatar(Uint8List.fromList(<int>[1, 2, 3]));

      expect(
        url,
        equals(
          'https://example.supabase.co/storage/v1/object/public/avatars/user-1/avatar.jpg?v=1',
        ),
      );
      expect(
        cubit.state.mapOrNull(loaded: (s) => s.profile.avatarUrl),
        equals(url),
      );
      await cubit.close();
    });
  });
}
