import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/focus/presentation/cubit/focus_cubit.dart';
import 'package:wsidappp/features/focus/presentation/pages/focus_page.dart';

void main() {
  group('FocusCubit', () {
    test('setDuration, start, pause/resume, stop, and completion alarm work', () async {
      bool alarmTriggered = false;
      final FocusCubit cubit = FocusCubit(
        tickDuration: const Duration(milliseconds: 20),
        onAlarm: () async {
          alarmTriggered = true;
        },
      );

      expect(cubit.state.selectedSeconds, 1800);
      expect(cubit.state.isRunning, false);

      cubit.setDuration(2);
      expect(cubit.state.selectedSeconds, 2);

      cubit.start();
      expect(cubit.state.isRunning, true);
      expect(cubit.state.remainingSeconds, 2);

      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(cubit.state.remainingSeconds, 1);

      cubit.togglePause();
      expect(cubit.state.isPaused, true);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(cubit.state.remainingSeconds, 1);

      cubit.togglePause();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(cubit.state.remainingSeconds, 0);
      expect(cubit.state.isCompleted, true);
      expect(alarmTriggered, true);

      cubit.stop();
      expect(cubit.state.isRunning, false);
      expect(cubit.state.isCompleted, false);
      expect(cubit.state.remainingSeconds, 2);

      await cubit.close();
    });
  });

  group('FocusPage', () {
    Widget buildThemed(ThemeData theme, FocusCubit cubit) {
      return MaterialApp(
        theme: theme,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FocusPage(focusCubit: cubit),
      );
    }

    testWidgets('renders Light theme picker, starts countdown, and shows completion dialog', (WidgetTester tester) async {
      bool alarmCalled = false;
      final FocusCubit cubit = FocusCubit(
        tickDuration: const Duration(milliseconds: 30),
        onAlarm: () async {
          alarmCalled = true;
        },
      )..setDuration(2);

      await tester.pumpWidget(buildThemed(buildLightTheme(), cubit));
      await tester.pumpAndSettle();

      expect(find.text('need a timed focus session?'), findsOneWidget);
      expect(find.text('set your preference'), findsOneWidget);
      expect(find.text('00:45:00'), findsOneWidget);
      expect(find.text('00:30:00'), findsOneWidget);
      expect(find.text('00:25:00'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('focus-start-btn')));
      await tester.pump();
      expect(find.text('00:02'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump(const Duration(milliseconds: 300));

      expect(alarmCalled, isTrue);
      expect(find.text('focus session complete!'), findsOneWidget);

      await tester.tap(find.text('done'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('need a timed focus session?'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('renders Dark theme FocusPage cleanly and supports pause and stop', (WidgetTester tester) async {
      final FocusCubit cubit = FocusCubit(
        tickDuration: const Duration(milliseconds: 50),
        onAlarm: () async {},
      );

      await tester.pumpWidget(buildThemed(buildDarkTheme(), cubit));
      await tester.pumpAndSettle();

      expect(find.text('need a timed focus session?'), findsOneWidget);

      await tester.tap(find.text('00:25:00'));
      await tester.pumpAndSettle();
      expect(cubit.state.selectedSeconds, 25 * 60);

      await tester.tap(find.byKey(const ValueKey<String>('focus-start-btn')));
      await tester.pump();
      expect(find.text('25:00'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('timer-pause-resume-btn')));
      await tester.pump();
      expect(find.text('resume'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('timer-stop-btn')));
      await tester.pumpAndSettle();
      expect(find.text('need a timed focus session?'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('FocusPage supports tap-to-type duration input (01:15:30)', (WidgetTester tester) async {
      final FocusCubit cubit = FocusCubit(
        tickDuration: const Duration(milliseconds: 50),
        onAlarm: () async {},
      );

      await tester.pumpWidget(buildThemed(buildLightTheme(), cubit));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('timer-edit-duration-btn')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-hours')),
        '01',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-minutes')),
        '15',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('duration-input-seconds')),
        '30',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('duration-input-confirm-btn')),
      );
      await tester.pumpAndSettle();

      expect(cubit.state.selectedSeconds, 4530);

      await tester.tap(find.byKey(const ValueKey<String>('focus-start-btn')));
      await tester.pump();
      expect(find.text('01:15:30'), findsOneWidget);

      await cubit.close();
    });
  });
}
