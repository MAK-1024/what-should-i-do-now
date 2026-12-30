import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';
import 'package:wsidappp/features/journal/domain/repositories/journal_repository.dart';
import 'package:wsidappp/features/journal/domain/repositories/notebook_repository.dart';
import 'package:wsidappp/features/journal/presentation/cubit/journal_cubit.dart';
import 'package:wsidappp/features/journal/presentation/cubit/journal_state.dart';
import 'package:wsidappp/features/journal/presentation/cubit/notebook_cubit.dart';
import 'package:wsidappp/features/journal/presentation/cubit/notebook_state.dart';
import 'package:wsidappp/features/journal/presentation/pages/journal_screen.dart';
import 'package:wsidappp/features/journal/presentation/widgets/freeform_notebook_view.dart';
import 'package:wsidappp/features/journal/presentation/widgets/journal_share_card.dart';

class _FakeJournalRepository implements JournalRepository {
  _FakeJournalRepository({
    this.userId = 'u1',
    List<JournalEntry>? initial,
  }) : _entries = initial ?? <JournalEntry>[];

  String? userId;
  final List<JournalEntry> _entries;

  @override
  String? get currentUserId => userId;

  @override
  Future<Either<Failure, List<JournalEntry>>> fetchEntries() async {
    if (userId == null) {
      return left(const AuthFailure(message: 'Sign in required'));
    }
    return right(List<JournalEntry>.from(_entries));
  }

  @override
  Future<Either<Failure, JournalEntry?>> getEntryForDate(DateTime date) async {
    final DateTime target = JournalEntry.normalizeDay(date);
    for (final JournalEntry e in _entries) {
      if (e.entryDate == target) return right(e);
    }
    return right(null);
  }

  @override
  Future<Either<Failure, JournalEntry>> upsertEntry({
    required DateTime date,
    required String didWell,
    required String failedBecause,
    required String fixTomorrow,
  }) async {
    final DateTime normalized = JournalEntry.normalizeDay(date);
    final DateTime now = DateTime.now();
    _entries.removeWhere((JournalEntry e) => e.entryDate == normalized);
    final JournalEntry saved = JournalEntry(
      id: 'je-${normalized.millisecondsSinceEpoch}',
      userId: userId ?? 'u1',
      entryDate: normalized,
      didWell: didWell.trim(),
      failedBecause: failedBecause.trim(),
      fixTomorrow: fixTomorrow.trim(),
      createdAt: now,
      updatedAt: now,
    );
    _entries.insert(0, saved);
    return right(saved);
  }

  @override
  Future<Either<Failure, Unit>> deleteEntry(String id) async {
    _entries.removeWhere((JournalEntry e) => e.id == id);
    return right(unit);
  }
}

class _FakeNotebookRepository implements NotebookRepository {
  _FakeNotebookRepository({
    this.userId = 'u1',
    List<NotebookPage>? initial,
  }) : _pages = initial ?? <NotebookPage>[];

  String? userId;
  final List<NotebookPage> _pages;

  @override
  String? get currentUserId => userId;

  @override
  Future<Either<Failure, List<NotebookPage>>> fetchPages() async {
    if (userId == null) {
      return left(const AuthFailure(message: 'Sign in required'));
    }
    return right(List<NotebookPage>.from(_pages));
  }

  @override
  Future<Either<Failure, NotebookPage>> createNewPage({
    String title = '',
    String content = '',
  }) async {
    final int nextNum = _pages.isEmpty
        ? 1
        : _pages.map((NotebookPage p) => p.pageNumber).reduce((a, b) => a > b ? a : b) + 1;
    final DateTime now = DateTime.now();
    final NotebookPage page = NotebookPage(
      id: 'np-$nextNum',
      userId: userId ?? 'u1',
      pageNumber: nextNum,
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
    );
    _pages.add(page);
    return right(page);
  }

  @override
  Future<Either<Failure, NotebookPage>> updatePage({
    required String id,
    required String title,
    required String content,
  }) async {
    final int idx = _pages.indexWhere((NotebookPage p) => p.id == id);
    if (idx < 0) return left(const ServerFailure(message: 'Not found'));
    final NotebookPage updated = _pages[idx].copyWith(
      title: title.trim(),
      content: content,
      updatedAt: DateTime.now(),
    );
    _pages[idx] = updated;
    return right(updated);
  }

  @override
  Future<Either<Failure, Unit>> deletePage(String id) async {
    _pages.removeWhere((NotebookPage p) => p.id == id);
    return right(unit);
  }
}

void main() {
  group('JournalCubit', () {
    test('emits JournalUnauthenticated when signed out', () async {
      final _FakeJournalRepository repo = _FakeJournalRepository(userId: null);
      final JournalCubit cubit = JournalCubit(repo);

      await cubit.loadEntries();
      expect(cubit.state, isA<JournalUnauthenticated>());

      await cubit.close();
    });

    test('saveEntry, selectDate, and deleteEntry manage entries cleanly', () async {
      final _FakeJournalRepository repo = _FakeJournalRepository();
      final JournalCubit cubit = JournalCubit(repo);
      final DateTime today = JournalEntry.normalizeDay(DateTime.now());

      await cubit.loadEntries();
      expect((cubit.state as JournalLoaded).entries, isEmpty);

      final bool saved = await cubit.saveEntry(
        date: today,
        didWell: 'Completed 3 deep work sessions',
        failedBecause: 'Scrolled social media after lunch',
        fixTomorrow: 'Keep phone in another room',
      );
      expect(saved, isTrue);
      final JournalLoaded loaded = cubit.state as JournalLoaded;
      expect(loaded.entries.length, 1);
      expect(loaded.selectedEntry?.didWell, 'Completed 3 deep work sessions');

      final bool deleted = await cubit.deleteEntry(loaded.entries.first.id);
      expect(deleted, isTrue);
      expect((cubit.state as JournalLoaded).entries, isEmpty);

      await cubit.close();
    });
  });

  group('JournalScreen & JournalShareCard', () {
    testWidgets('renders spiral notebook card and share buttons for today entry', (WidgetTester tester) async {
      final DateTime today = JournalEntry.normalizeDay(DateTime.now());
      final _FakeJournalRepository repo = _FakeJournalRepository(
        initial: <JournalEntry>[
          JournalEntry(
            id: 'je-1',
            userId: 'u1',
            entryDate: today,
            didWell: 'Stayed consistent with deep work',
            failedBecause: 'Skipped reading after lunch',
            fixTomorrow: 'Start 1 hour earlier',
            createdAt: today,
            updatedAt: today,
          ),
        ],
      );
      final JournalCubit cubit = JournalCubit(repo);
      final NotebookCubit notebookCubit = NotebookCubit(_FakeNotebookRepository());
      await cubit.loadEntries();
      await notebookCubit.loadPages();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: JournalScreen(cubit: cubit, notebookCubit: notebookCubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(JournalShareCard), findsOneWidget);
      expect(find.text("Da'oob • دَؤوب"), findsOneWidget);
      expect(find.text('Stayed consistent with deep work'), findsOneWidget);
      expect(find.text('Skipped reading after lunch'), findsOneWidget);
      expect(find.text('Start 1 hour earlier'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('journal-share-image-btn')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('journal-share-text-btn')),
        findsOneWidget,
      );

      // Switch to Freeform Notebook mode
      await tester.tap(find.text('Notebook'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FreeformNotebookView), findsOneWidget);

      await cubit.close();
      await notebookCubit.close();
    });
  });

  group('NotebookCubit', () {
    test('emits NotebookUnauthenticated when signed out', () async {
      final _FakeNotebookRepository repo = _FakeNotebookRepository(userId: null);
      final NotebookCubit cubit = NotebookCubit(repo);

      await cubit.loadPages();
      expect(cubit.state, isA<NotebookUnauthenticated>());

      await cubit.close();
    });

    test('creates numbered pages, saves edits, and deletes pages', () async {
      final _FakeNotebookRepository repo = _FakeNotebookRepository();
      final NotebookCubit cubit = NotebookCubit(repo);

      await cubit.loadPages();
      expect((cubit.state as NotebookLoaded).pages, isEmpty);

      final int? idx1 = await cubit.createNewPage(title: 'Idea 1');
      final int? idx2 = await cubit.createNewPage(title: 'Idea 2');
      expect(idx1, 0);
      expect(idx2, 1);
      expect((cubit.state as NotebookLoaded).pages.last.pageNumber, 2);

      final String pageId = (cubit.state as NotebookLoaded).pages.first.id;
      final bool saved = await cubit.savePage(
        id: pageId,
        title: 'Updated Idea',
        content: 'Freeform notes here',
      );
      expect(saved, isTrue);
      expect((cubit.state as NotebookLoaded).pages.first.title, 'Updated Idea');

      final bool deleted = await cubit.deletePage(pageId);
      expect(deleted, isTrue);
      expect((cubit.state as NotebookLoaded).pages.length, 1);

      await cubit.close();
    });

    testWidgets('renders dark mode notebook paper in Arabic RTL cleanly', (WidgetTester tester) async {
      final _FakeJournalRepository journalRepo = _FakeJournalRepository();
      final _FakeNotebookRepository notebookRepo = _FakeNotebookRepository(
        initial: <NotebookPage>[
          NotebookPage(
            id: 'np-1',
            userId: 'u1',
            pageNumber: 1,
            title: 'أفكار اليوم',
            content: 'تدوينة حرة في الوضع الليلي',
            createdAt: DateTime(2026, 12, 30),
            updatedAt: DateTime(2026, 12, 30),
          ),
        ],
      );
      final JournalCubit journalCubit = JournalCubit(journalRepo);
      final NotebookCubit notebookCubit = NotebookCubit(notebookRepo);
      await journalCubit.loadEntries();
      await notebookCubit.loadPages();

      await tester.pumpWidget(
        MaterialApp(
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: ThemeMode.dark,
          locale: const Locale('ar'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: JournalScreen(cubit: journalCubit, notebookCubit: notebookCubit),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Switch to Freeform Notebook mode in Arabic
      await tester.tap(find.text('دفتر حر'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(FreeformNotebookView), findsOneWidget);
      expect(find.text('أفكار اليوم'), findsOneWidget);
      expect(find.text('صفحة 1 / 1'), findsOneWidget);

      await journalCubit.close();
      await notebookCubit.close();
    });
  });
}
