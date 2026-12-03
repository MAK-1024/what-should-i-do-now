import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/suggestion/presentation/widgets/home_suggestion_page_widgets/sections/suggestion_category_filter_chips.dart';

void main() {
  final DateTime now = DateTime.utc(2026);
  final List<Category> categories = <Category>[
    Category(
      id: 'cat-health',
      userId: 'user-1',
      name: 'Health',
      icon: 'heart',
      color: '#FFB6AD',
      createdAt: now,
    ),
    Category(
      id: 'cat-work',
      userId: 'user-1',
      name: 'Work',
      icon: 'work',
      color: '#B4D0FB',
      createdAt: now,
    ),
  ];

  Widget buildHarness({
    required String? selectedCategoryId,
    required ValueChanged<String?> onSelectCategory,
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SuggestionCategoryFilterChips(
          categories: categories,
          selectedCategoryId: selectedCategoryId,
          onSelectCategory: onSelectCategory,
        ),
      ),
    );
  }

  testWidgets('renders All and category chips and notifies on tap',
      (WidgetTester tester) async {
    String? tappedCategoryId = 'initial';

    await tester.pumpWidget(
      buildHarness(
        selectedCategoryId: null,
        onSelectCategory: (String? id) => tappedCategoryId = id,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('all'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Work'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('suggestion-chip-cat-work')));
    await tester.pumpAndSettle();
    expect(tappedCategoryId, equals('cat-work'));

    await tester.tap(find.byKey(const ValueKey<String>('suggestion-chip-all')));
    await tester.pumpAndSettle();
    expect(tappedCategoryId, isNull);
  });
}
