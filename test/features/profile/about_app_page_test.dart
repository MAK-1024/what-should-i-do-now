import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/profile/presentation/pages/about_app_page.dart';

void main() {
  final PackageInfo fakePackageInfo = PackageInfo(
    appName: 'What Should I Do?',
    packageName: 'com.wsid.app',
    version: '2.4.1',
    buildNumber: '42',
  );

  Widget buildTestable(Locale locale) {
    return MaterialApp(
      theme: buildLightTheme(),
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: AboutAppPage(
        packageInfoFuture: Future<PackageInfo>.value(fakePackageInfo),
      ),
    );
  }

  testWidgets(
      'AboutAppPage renders logo, dynamic version badge, and headings in English without overflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestable(const Locale('en')));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (Widget w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName == AppAssets.appIcon,
      ),
      findsOneWidget,
    );
    expect(find.text("Da'oob - دَؤوب"), findsOneWidget);
    expect(find.text('Version 2.4.1 (42)'), findsOneWidget);
    expect(find.text('Why "Da\'oob" (دَؤوب)?'), findsOneWidget);
    expect(
      find.textContaining("Al-Mu'jam Al-Wasit"),
      findsOneWidget,
    );
    expect(find.text('Our Mission'), findsOneWidget);
    expect(find.text("© 2026 Da'oob - دَؤوب"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AboutAppPage renders RTL layout, logo, dynamic version badge, and headings in Arabic without overflow',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestable(const Locale('ar')));
    await tester.pumpAndSettle();

    expect(find.text("Da'oob - دَؤوب"), findsOneWidget);
    expect(find.text('الإصدار 2.4.1 (42)'), findsOneWidget);
    expect(find.text("معنى الاسم: دَؤوب (Da'oob)"), findsOneWidget);
    expect(
      find.textContaining('المعجم الوسيط'),
      findsOneWidget,
    );
    expect(find.text('رسالتنا'), findsOneWidget);
    expect(find.text("© 2026 Da'oob - دَؤوب"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AboutAppPage renders Name Meaning card in Italian',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestable(const Locale('it')));
    await tester.pumpAndSettle();

    expect(find.text('Perché "Da\'oob" (دَؤوب)?'), findsOneWidget);
    expect(
      find.textContaining('Lisan Al-Arab'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
