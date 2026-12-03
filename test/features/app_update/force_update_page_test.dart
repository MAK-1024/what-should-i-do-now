import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/presentation/pages/force_update_page.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';

void main() {
  const AppVersionConfig sampleConfig = AppVersionConfig(
    minSupportedVersion: '1.1.0',
    latestVersion: '1.2.0',
    androidStoreUrl: 'https://play.google.com/store/apps/details?id=com.wsid',
    iosStoreUrl: 'https://apps.apple.com/app/id123456',
    webAppUrl: 'https://wsid.app',
  );

  testWidgets(
      'ForceUpdatePage renders mascot, version badge, non-dismissible PopScope, and launches store URL',
      (WidgetTester tester) async {
    Uri? launchedUri;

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
        home: ForceUpdatePage(
          currentVersion: '1.0.0',
          config: sampleConfig,
          onLaunchStoreUrl: (Uri uri) async {
            launchedUri = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify PopScope prevents back dismissal
    final PopScope popScope = tester.widget<PopScope>(find.byType(PopScope));
    expect(popScope.canPop, isFalse);

    // Verify UI texts and version badge
    expect(find.text('v1.0.0 → v1.2.0'), findsOneWidget);
    expect(find.text('time for a quick refresh!'), findsOneWidget);
    expect(
      find.text(
        'A newer version of What Should I Do? is ready with important improvements. Please update to continue.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(WsidButton, 'update now'), findsOneWidget);

    // Tap update now -> launches URL
    await tester.tap(find.widgetWithText(WsidButton, 'update now'));
    await tester.pump();
    expect(launchedUri, isNotNull);
  });
}
