import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart';
import 'package:wsidappp/features/profile/domain/usecases/delete_account_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/update_profile_use_case.dart';
import 'package:wsidappp/features/profile/domain/usecases/upload_avatar_use_case.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/pages/change_password_page.dart';
import 'package:wsidappp/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/dialogs/choose_avatar_sheet.dart';

class _FakeAuthRepository extends Fake implements AuthRepository {
  @override
  Future<Either<Failure, UserProfile?>> getCurrentProfile() async => right(
        UserProfile(
          id: 'u-1',
          displayName: 'Alex',
          createdAt: DateTime.utc(2026),
        ),
      );
}

class _FakeProfileRepository implements ProfileRepository {
  String? lastUpdatedName;
  String? lastUpdatedAvatarUrl;

  @override
  Future<Either<Failure, UserProfile>> updateProfile({
    required String displayName,
    String? avatarUrl,
  }) async {
    lastUpdatedName = displayName;
    lastUpdatedAvatarUrl = avatarUrl;
    return right(
      UserProfile(
        id: 'u-1',
        displayName: displayName,
        avatarUrl: avatarUrl,
        createdAt: DateTime.utc(2026),
      ),
    );
  }

  @override
  Future<Either<Failure, String>> uploadAvatar(Uint8List bytes) async =>
      right('https://example.supabase.co/storage/v1/object/public/avatars/u-1/avatar.jpg?v=1');

  @override
  Future<Either<Failure, void>> deleteAccount() async => right(null);
}

void main() {
  testWidgets(
      'EditProfilePage updates display name and opens ChooseAvatarSheet with gallery & mascot options',
      (WidgetTester tester) async {
    final _FakeProfileRepository profileRepo = _FakeProfileRepository();
    final ProfileCubit profileCubit = ProfileCubit(
      GetCurrentProfileUseCase(_FakeAuthRepository()),
      UpdateProfileUseCase(profileRepo),
      DeleteAccountUseCase(profileRepo),
      UploadAvatarUseCase(profileRepo),
    );
    await profileCubit.loadProfile();

    final UserProfile initialProfile = UserProfile(
      id: 'u-1',
      displayName: 'Alex',
      avatarUrl: 'https://example.supabase.co/storage/v1/object/public/avatars/u-1/avatar.jpg?v=1',
      createdAt: DateTime.utc(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ProfileCubit>.value(
          value: profileCubit,
          child: EditProfilePage(
            profile: initialProfile,
            showPasswordSection: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open avatar sheet and verify gallery button + mascot options appear.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(ChooseAvatarSheet), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == AppAssets.mascotBlue,
      ),
      findsOneWidget,
    );

    // Select a mascot avatar and confirm.
    await tester.tap(find.byWidgetPredicate(
      (Widget w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == AppAssets.mascotBlue,
    ));
    await tester.tap(find.text('Save changes').last);
    await tester.pumpAndSettle();

    // Edit display name and save.
    await tester.enterText(find.byType(TextFormField).first, 'Sam');
    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(profileRepo.lastUpdatedName, equals('Sam'));
    expect(profileRepo.lastUpdatedAvatarUrl, equals(AppAssets.mascotBlue));
    expect(find.text('Profile updated'), findsOneWidget);
    await profileCubit.close();
  });

  testWidgets(
      'EditProfilePage shows Change Password tile when email provider and navigates to ChangePasswordPage',
      (WidgetTester tester) async {
    final _FakeProfileRepository profileRepo = _FakeProfileRepository();
    final ProfileCubit profileCubit = ProfileCubit(
      GetCurrentProfileUseCase(_FakeAuthRepository()),
      UpdateProfileUseCase(profileRepo),
      DeleteAccountUseCase(profileRepo),
      UploadAvatarUseCase(profileRepo),
    );
    await profileCubit.loadProfile();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildLightTheme(),
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ProfileCubit>.value(
          value: profileCubit,
          child: EditProfilePage(
            profile: UserProfile(
              id: 'u-1',
              displayName: 'Alex',
              createdAt: DateTime.utc(2026),
            ),
            showPasswordSection: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('change password'), findsOneWidget);
    await tester.tap(find.text('change password'));
    await tester.pumpAndSettle();

    expect(find.byType(ChangePasswordPage), findsOneWidget);
    await profileCubit.close();
  });
}
