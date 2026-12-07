// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:flutter_test/flutter_test.dart';
// import 'package:fpdart/fpdart.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:wsidappp/config/theme/app_theme.dart';
// import 'package:wsidappp/core/constants/app_assets.dart';
// import 'package:wsidappp/core/errors/failure.dart';
// import 'package:wsidappp/core/l10n/app_localizations.dart';
// import 'package:wsidappp/core/services/notification_service.dart';
// import 'package:wsidappp/core/settings/app_settings_cubit.dart';
// import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
// import 'package:wsidappp/features/auth/domain/repositories/auth_repository.dart';
// import 'package:wsidappp/features/auth/domain/usecases/get_current_profile_use_case.dart';
// import 'package:wsidappp/features/profile/domain/repositories/profile_repository.dart';
// import 'package:wsidappp/features/profile/domain/usecases/delete_account_use_case.dart';
// import 'package:wsidappp/features/profile/domain/usecases/update_profile_use_case.dart';
// import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
// import 'package:wsidappp/features/profile/presentation/pages/edit_profile_page.dart';
// import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/profile_header_card.dart';
// import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/dialogs/choose_avatar_sheet.dart';
// import 'package:wsidappp/shared/widgets/wsid_icon_button.dart';
//
// class _FakeAuthRepo implements AuthRepository {
//   _FakeAuthRepo(this.profile);
//   final UserProfile profile;
//
//   @override
//   Future<Either<Failure, UserProfile?>> getCurrentProfile() async =>
//       right(profile);
//
//   @override
//   dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
// }
//
// class _FakeProfileRepo implements ProfileRepository {
//   _FakeProfileRepo(this.profile);
//   UserProfile profile;
//
//   @override
//   Future<Either<Failure, UserProfile>> updateProfile({
//     required String displayName,
//   }) async {
//     profile = profile.copyWith(displayName: displayName);
//     return right(profile);
//   }
//
//   @override
//   dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
// }
//
// class _MockNotificationService implements NotificationService {
//   @override
//   Future<bool> isPermissionGranted() async => false;
//
//   @override
//   dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
// }
//
// void main() {
//   TestWidgetsFlutterBinding.ensureInitialized();
//
//   testWidgets(
//     'ProfileHeaderCard opens EditProfilePage and ChooseAvatarSheet updates avatar & name',
//     (WidgetTester tester) async {
//       SharedPreferences.setMockInitialValues(<String, Object>{});
//       final prefs = await SharedPreferences.getInstance();
//       final settingsCubit =
//           AppSettingsCubit(prefs, _MockNotificationService());
//
//       final initialProfile = UserProfile(
//         id: 'u1',
//         displayName: 'Alex',
//         createdAt: DateTime(2026),
//       );
//       final profileCubit = ProfileCubit(
//         GetCurrentProfileUseCase(_FakeAuthRepo(initialProfile)),
//         UpdateProfileUseCase(_FakeProfileRepo(initialProfile)),
//         DeleteAccountUseCase(_FakeProfileRepo(initialProfile)),
//       );
//       await profileCubit.loadProfile();
//
//       await tester.pumpWidget(
//         MultiBlocProvider(
//           providers: [
//             BlocProvider<AppSettingsCubit>.value(value: settingsCubit),
//             BlocProvider<ProfileCubit>.value(value: profileCubit),
//           ],
//           child: MaterialApp(
//             theme: buildLightTheme(),
//             locale: const Locale('en'),
//             localizationsDelegates: const [
//               AppLocalizations.delegate,
//               GlobalMaterialLocalizations.delegate,
//               GlobalWidgetsLocalizations.delegate,
//               GlobalCupertinoLocalizations.delegate,
//             ],
//             supportedLocales: AppLocalizations.supportedLocales,
//             home: Scaffold(
//               body: ProfileHeaderCard(
//                 profile: initialProfile,
//                 isSaving: false,
//               ),
//             ),
//           ),
//         ),
//       );
//
//       expect(find.text('welcome,'), findsOneWidget);
//       expect(find.text('Alex'), findsOneWidget);
//       expect(find.byType(WsidIconButton), findsOneWidget);
//
//       await tester.tap(find.byIcon(Icons.edit_outlined));
//       await tester.pumpAndSettle();
//
//       expect(find.byType(EditProfilePage), findsOneWidget);
//
//       // Open ChooseAvatarSheet from EditProfilePage
//       await tester.tap(find.byIcon(Icons.edit_outlined));
//       await tester.pumpAndSettle();
//
//       expect(find.byType(ChooseAvatarSheet), findsOneWidget);
//       expect(find.text('choose your avatar,'), findsOneWidget);
//       expect(find.text('customize your journey'), findsOneWidget);
//
//       // Select blue mascot
//       final blueMascot = find.byWidgetPredicate(
//         (widget) =>
//             widget is Image &&
//             widget.image is AssetImage &&
//             (widget.image as AssetImage).assetName == AppAssets.mascotBlue,
//       );
//       await tester.tap(blueMascot);
//       await tester.pumpAndSettle();
//
//       await tester.tap(find.text('save changes').last);
//       await tester.pumpAndSettle();
//
//       expect(find.byType(ChooseAvatarSheet), findsNothing);
//
//       // Update display name and save EditProfilePage
//       await tester.enterText(find.byType(TextFormField).first, 'Jordan');
//       await tester.tap(find.text('save changes'));
//       await tester.pumpAndSettle();
//
//       expect(find.byType(EditProfilePage), findsNothing);
//       expect(settingsCubit.state.avatarAsset, AppAssets.mascotBlue);
//       expect(
//         profileCubit.state.maybeWhen(
//           loaded: (p, _, _) => p.displayName,
//           orElse: () => null,
//         ),
//         'Jordan',
//       );
//     },
//   );
// }
