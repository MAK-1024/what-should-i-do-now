import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/app_update/data/services/play_store_in_app_update_service.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/presentation/pages/force_update_page.dart';

void main() {
  group('PlayStoreInAppUpdateService', () {
    test('skips checkAvailability on Web and non-Android platforms', () async {
      bool called = false;

      final AppUpdateInfo? webResult =
          await PlayStoreInAppUpdateService.checkAvailability(
        isWebOverride: true,
        platformOverride: TargetPlatform.android,
        checkForUpdate: () async {
          called = true;
          throw StateError('should not be called');
        },
      );
      final AppUpdateInfo? iosResult =
          await PlayStoreInAppUpdateService.checkAvailability(
        isWebOverride: false,
        platformOverride: TargetPlatform.iOS,
        checkForUpdate: () async {
          called = true;
          throw StateError('should not be called');
        },
      );

      expect(webResult, isNull);
      expect(iosResult, isNull);
      expect(called, isFalse);
    });

    test('checkAvailability returns AppUpdateInfo when update is available without auto-installing', () async {
      final AppUpdateInfo? result =
          await PlayStoreInAppUpdateService.checkAvailability(
        isWebOverride: false,
        platformOverride: TargetPlatform.android,
        checkForUpdate: () async => AppUpdateInfo(
          updateAvailability: UpdateAvailability.updateAvailable,
          immediateUpdateAllowed: true,
          immediateAllowedPreconditions: const <int>[],
          flexibleUpdateAllowed: false,
          flexibleAllowedPreconditions: const <int>[],
          availableVersionCode: 10,
          installStatus: InstallStatus.unknown,
          packageName: 'com.moukhtar.wsidappp',
          clientVersionStalenessDays: null,
          updatePriority: 0,
        ),
      );

      expect(result, isNotNull);
      expect(result!.immediateUpdateAllowed, isTrue);
    });

    test('checkAvailability fails silently when checkForUpdate throws', () async {
      final AppUpdateInfo? result =
          await PlayStoreInAppUpdateService.checkAvailability(
        isWebOverride: false,
        platformOverride: TargetPlatform.android,
        checkForUpdate: () async => throw Exception('Play Store unavailable'),
      );

      expect(result, isNull);
    });

    test('performImmediateUpdate returns false when update throws', () async {
      final bool result =
          await PlayStoreInAppUpdateService.performImmediateUpdate(
        isWebOverride: false,
        platformOverride: TargetPlatform.android,
        performImmediateUpdate: () async => throw Exception('Failed'),
      );

      expect(result, isFalse);
    });
  });

  group('ForceUpdatePage Play Store button behavior', () {
    Widget wrap(Widget child) {
      return MaterialApp(
        theme: buildLightTheme(),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      );
    }

    testWidgets('calls performImmediateUpdate first when allowed and falls back to Play Store URL on failure', (WidgetTester tester) async {
      bool immediateCalled = false;
      Uri? launchedUri;

      await tester.pumpWidget(
        wrap(
          ForceUpdatePage(
            currentVersion: '1.0.0',
            config: const AppVersionConfig(
              minSupportedVersion: '1.0.0',
              latestVersion: '',
              androidStoreUrl: PlayStoreInAppUpdateService.playStoreUrl,
            ),
            isPlayStoreUpdateAvailable: true,
            immediateUpdateAllowed: true,
            onPerformImmediateUpdate: () async {
              immediateCalled = true;
              return false;
            },
            onLaunchStoreUrl: (Uri uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('update now'));
      await tester.pump();

      expect(immediateCalled, isTrue);
      expect(
        launchedUri?.toString(),
        PlayStoreInAppUpdateService.playStoreUrl,
      );
    });
  });
}
