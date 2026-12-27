import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/challenges/domain/entities/challenge.dart';
import 'package:wsidappp/features/challenges/domain/repositories/challenges_repository.dart';
import 'package:wsidappp/features/challenges/presentation/cubit/challenges_cubit.dart';
import 'package:wsidappp/features/challenges/presentation/cubit/challenges_state.dart';
import 'package:wsidappp/features/challenges/presentation/pages/challenges_screen.dart';

class _FakeChallengesRepository implements ChallengesRepository {
  _FakeChallengesRepository({
    this.userId = 'u1',
    List<Challenge>? initial,
  }) : _challenges = initial ?? <Challenge>[];

  String? userId;
  final List<Challenge> _challenges;

  @override
  String? get currentUserId => userId;

  @override
  Future<Either<Failure, List<Challenge>>> fetchMyChallenges() async {
    if (userId == null) {
      return left(const AuthFailure(message: 'Sign in required'));
    }
    return right(List<Challenge>.from(_challenges));
  }

  @override
  Future<Either<Failure, Challenge>> createChallenge({
    required String title,
    int targetMinutes = 0,
    required DateTime startDate,
    required DateTime endDate,
    bool isBlind = false,
  }) async {
    final Challenge created = Challenge(
      id: 'ch-${_challenges.length + 1}',
      title: title,
      inviteCode: 'ABC123',
      targetMinutes: targetMinutes,
      startDate: startDate,
      endDate: endDate,
      isBlind: isBlind,
      createdBy: userId ?? 'u1',
      createdAt: DateTime.now(),
      members: <ChallengeMember>[
        ChallengeMember(
          id: 'm1',
          challengeId: 'ch-${_challenges.length + 1}',
          userId: userId ?? 'u1',
          joinedAt: DateTime.now(),
          displayName: 'Alex',
        ),
      ],
    );
    _challenges.insert(0, created);
    return right(created);
  }

  @override
  Future<Either<Failure, Challenge>> joinChallengeByCode(String code) async {
    if (code.trim().toUpperCase() != 'JOIN99') {
      return left(const ServerFailure(message: 'Invalid invite code'));
    }
    final Challenge joined = Challenge(
      id: 'ch-joined',
      title: 'Deep Work Week',
      inviteCode: 'JOIN99',
      targetMinutes: 30,
      startDate: DateTime.now().subtract(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 5)),
      createdBy: 'u2',
      createdAt: DateTime.now(),
      members: <ChallengeMember>[
        ChallengeMember(
          id: 'm1',
          challengeId: 'ch-joined',
          userId: 'u2',
          joinedAt: DateTime.now(),
          displayName: 'Sam',
        ),
        ChallengeMember(
          id: 'm2',
          challengeId: 'ch-joined',
          userId: userId ?? 'u1',
          joinedAt: DateTime.now(),
          displayName: 'Alex',
        ),
      ],
    );
    _challenges.add(joined);
    return right(joined);
  }

  @override
  Future<Either<Failure, ChallengeCheckIn>> checkInToday(
    String challengeId,
  ) async {
    final DateTime today = Challenge.normalizeDay(DateTime.now());
    final ChallengeCheckIn checkIn = ChallengeCheckIn(
      id: 'ci-today',
      challengeId: challengeId,
      userId: userId ?? 'u1',
      checkDate: today,
      completed: true,
      createdAt: DateTime.now(),
    );
    final int idx = _challenges.indexWhere((Challenge c) => c.id == challengeId);
    if (idx != -1) {
      final Challenge existing = _challenges[idx];
      _challenges[idx] = Challenge(
        id: existing.id,
        title: existing.title,
        inviteCode: existing.inviteCode,
        targetMinutes: existing.targetMinutes,
        startDate: existing.startDate,
        endDate: existing.endDate,
        createdBy: existing.createdBy,
        createdAt: existing.createdAt,
        members: existing.members,
        checkIns: <ChallengeCheckIn>[...existing.checkIns, checkIn],
      );
    }
    return right(checkIn);
  }

  @override
  Future<Either<Failure, Unit>> leaveChallenge(String challengeId) async {
    _challenges.removeWhere((Challenge c) => c.id == challengeId);
    return right(unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteChallenge(String challengeId) async {
    _challenges.removeWhere((Challenge c) => c.id == challengeId);
    return right(unit);
  }
}

void main() {
  group('ChallengesCubit', () {
    test('emits ChallengesUnauthenticated when signed out', () async {
      final _FakeChallengesRepository repo =
          _FakeChallengesRepository(userId: null);
      final ChallengesCubit cubit = ChallengesCubit(repo);

      await cubit.loadChallenges();
      expect(cubit.state, isA<ChallengesUnauthenticated>());

      await cubit.close();
    });

    test('createChallenge, joinByCode, and checkInToday update loaded state', () async {
      final _FakeChallengesRepository repo = _FakeChallengesRepository();
      final ChallengesCubit cubit = ChallengesCubit(repo);

      await cubit.loadChallenges();
      expect((cubit.state as ChallengesLoaded).challenges, isEmpty);

      final bool created = await cubit.createChallenge(
        title: 'Read 20 mins',
        targetMinutes: 20,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 6)),
      );
      expect(created, isTrue);
      expect((cubit.state as ChallengesLoaded).challenges.length, 1);

      final bool joined = await cubit.joinByCode('join99');
      expect(joined, isTrue);
      expect((cubit.state as ChallengesLoaded).challenges.length, 2);

      final bool checkedIn = await cubit.checkInToday('ch-joined');
      expect(checkedIn, isTrue);
      final Challenge joinedChallenge = (cubit.state as ChallengesLoaded)
          .challenges
          .firstWhere((Challenge c) => c.id == 'ch-joined');
      expect(
        joinedChallenge.hasCheckedInOn('u1', DateTime.now()),
        isTrue,
      );

      await cubit.close();
    });
  });

  group('ChallengesScreen Blind Reveal UI', () {
    testWidgets('shows blind mystery badge for other members and updates after check-in', (WidgetTester tester) async {
      final DateTime today = Challenge.normalizeDay(DateTime.now());
      final DateTime yesterday = today.subtract(const Duration(days: 1));
      final _FakeChallengesRepository repo = _FakeChallengesRepository(
        initial: <Challenge>[
          Challenge(
            id: 'c1',
            title: 'Morning Focus',
            inviteCode: 'XYZ789',
            targetMinutes: 25,
            startDate: yesterday,
            endDate: today.add(const Duration(days: 5)),
            isBlind: true,
            createdBy: 'u1',
            createdAt: yesterday,
            members: <ChallengeMember>[
              ChallengeMember(
                id: 'm1',
                challengeId: 'c1',
                userId: 'u1',
                joinedAt: yesterday,
                displayName: 'Alex',
              ),
              ChallengeMember(
                id: 'm2',
                challengeId: 'c1',
                userId: 'u2',
                joinedAt: yesterday,
                displayName: 'Sam',
              ),
            ],
            checkIns: <ChallengeCheckIn>[
              ChallengeCheckIn(
                id: 'ci-prev',
                challengeId: 'c1',
                userId: 'u2',
                checkDate: yesterday,
                completed: true,
                createdAt: yesterday,
              ),
            ],
          ),
        ],
      );
      final ChallengesCubit cubit = ChallengesCubit(repo);
      await cubit.loadChallenges();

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
          home: ChallengesScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Morning Focus'), findsOneWidget);
      expect(find.text('XYZ789'), findsOneWidget);
      // Other member shows name + locked '?' badge in blind mode for today:
      expect(find.text('Sam · ?'), findsOneWidget);
      // Past day reveal shows Sam's name:
      expect(find.text('Sam'), findsOneWidget);
      expect(find.text('Check in Today'), findsOneWidget);

      await tester.tap(find.text('Check in Today'));
      await tester.pumpAndSettle();

      expect(find.text('Checked in today'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('live mode (isBlind: false) shows other members today status immediately', (WidgetTester tester) async {
      final DateTime today = Challenge.normalizeDay(DateTime.now());
      final _FakeChallengesRepository repo = _FakeChallengesRepository(
        initial: <Challenge>[
          Challenge(
            id: 'c-live',
            title: 'Live Habit',
            inviteCode: 'LIVE99',
            targetMinutes: 15,
            startDate: today,
            endDate: today.add(const Duration(days: 5)),
            isBlind: false,
            createdBy: 'u1',
            createdAt: today,
            members: <ChallengeMember>[
              ChallengeMember(
                id: 'm1',
                challengeId: 'c-live',
                userId: 'u1',
                joinedAt: today,
                displayName: 'Alex',
              ),
              ChallengeMember(
                id: 'm2',
                challengeId: 'c-live',
                userId: 'u2',
                joinedAt: today,
                displayName: 'Sam',
              ),
            ],
            checkIns: <ChallengeCheckIn>[
              ChallengeCheckIn(
                id: 'ci-sam',
                challengeId: 'c-live',
                userId: 'u2',
                checkDate: today,
                completed: true,
                createdAt: today,
              ),
            ],
          ),
        ],
      );
      final ChallengesCubit cubit = ChallengesCubit(repo);
      await cubit.loadChallenges();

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
          home: ChallengesScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Live Habit'), findsOneWidget);
      expect(find.text('Mystery Mode'), findsNothing);
      expect(find.text('?'), findsNothing);
      expect(find.text('Sam'), findsOneWidget);

      await cubit.close();
    });

    testWidgets('creator sees Delete Challenge and non-creator sees Leave Challenge', (WidgetTester tester) async {
      final DateTime today = Challenge.normalizeDay(DateTime.now());
      final _FakeChallengesRepository repo = _FakeChallengesRepository(
        userId: 'u1',
        initial: <Challenge>[
          Challenge(
            id: 'c-own',
            title: 'My Challenge',
            inviteCode: 'OWN111',
            targetMinutes: 10,
            startDate: today,
            endDate: today.add(const Duration(days: 3)),
            createdBy: 'u1',
            createdAt: today,
          ),
          Challenge(
            id: 'c-other',
            title: 'Friend Challenge',
            inviteCode: 'FRD222',
            targetMinutes: 10,
            startDate: today,
            endDate: today.add(const Duration(days: 3)),
            createdBy: 'u2',
            createdAt: today,
          ),
          Challenge(
            id: 'c-keep',
            title: 'Keep Challenge',
            inviteCode: 'KEP333',
            targetMinutes: 10,
            startDate: today,
            endDate: today.add(const Duration(days: 3)),
            createdBy: 'u2',
            createdAt: today,
          ),
        ],
      );
      final ChallengesCubit cubit = ChallengesCubit(repo);
      await cubit.loadChallenges();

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
          home: ChallengesScreen(cubit: cubit),
        ),
      );
      await tester.pumpAndSettle();

      // Creator opens menu on own challenge -> Delete Challenge
      await tester.tap(find.byKey(const ValueKey<String>('challenge-menu-c-own')));
      await tester.pumpAndSettle();
      expect(find.text('Delete Challenge'), findsOneWidget);
      await tester.tap(find.text('Delete Challenge'));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('My Challenge'), findsNothing);

      // Non-creator opens menu on friend challenge -> Leave Challenge
      await tester.tap(find.byKey(const ValueKey<String>('challenge-menu-c-other')));
      await tester.pumpAndSettle();
      expect(find.text('Leave Challenge'), findsOneWidget);
      await tester.tap(find.text('Leave Challenge'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave Challenge').last);
      await tester.pumpAndSettle();
      expect(find.text('Friend Challenge'), findsNothing);
      expect(find.text('Keep Challenge'), findsOneWidget);

      await cubit.close();
    });
  });
}
