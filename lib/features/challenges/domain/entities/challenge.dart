import 'package:equatable/equatable.dart';

/// A single daily accountability check-in row from `public.challenge_checkins`.
class ChallengeCheckIn extends Equatable {
  const ChallengeCheckIn({
    required this.id,
    required this.challengeId,
    required this.userId,
    required this.checkDate,
    required this.completed,
    required this.createdAt,
  });

  final String id;
  final String challengeId;
  final String userId;

  /// Normalized local calendar date (`yyyy-MM-dd`).
  final DateTime checkDate;
  final bool completed;
  final DateTime createdAt;

  static DateTime parseDateOnly(String raw) {
    final DateTime parsed = DateTime.parse(raw);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static String formatDateOnly(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  factory ChallengeCheckIn.fromJson(Map<String, dynamic> json) {
    return ChallengeCheckIn(
      id: json['id'] as String,
      challengeId: json['challenge_id'] as String,
      userId: json['user_id'] as String,
      checkDate: parseDateOnly(json['check_date'] as String),
      completed: (json['completed'] as bool?) ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        challengeId,
        userId,
        checkDate,
        completed,
        createdAt,
      ];
}

/// A member row from `public.challenge_members`.
class ChallengeMember extends Equatable {
  const ChallengeMember({
    required this.id,
    required this.challengeId,
    required this.userId,
    required this.joinedAt,
    this.displayName,
  });

  final String id;
  final String challengeId;
  final String userId;
  final DateTime joinedAt;
  final String? displayName;

  factory ChallengeMember.fromJson(
    Map<String, dynamic> json, {
    String? displayName,
  }) {
    final String? rowName = (json['display_name'] as String?)?.trim();
    final String? resolvedName = (rowName != null && rowName.isNotEmpty)
        ? rowName
        : (displayName != null && displayName.trim().isNotEmpty
            ? displayName.trim()
            : null);
    return ChallengeMember(
      id: json['id'] as String,
      challengeId: json['challenge_id'] as String,
      userId: json['user_id'] as String,
      joinedAt: DateTime.parse(json['joined_at'] as String),
      displayName: resolvedName,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        challengeId,
        userId,
        joinedAt,
        displayName,
      ];
}

/// An accountability challenge from `public.challenges` with hydrated
/// members and check-ins.
class Challenge extends Equatable {
  const Challenge({
    required this.id,
    required this.title,
    required this.inviteCode,
    required this.targetMinutes,
    required this.startDate,
    required this.endDate,
    this.isBlind = false,
    required this.createdBy,
    required this.createdAt,
    this.members = const <ChallengeMember>[],
    this.checkIns = const <ChallengeCheckIn>[],
  });

  final String id;
  final String title;
  final String inviteCode;
  final int targetMinutes;
  final DateTime startDate;
  final DateTime endDate;
  final bool isBlind;
  final String createdBy;
  final DateTime createdAt;
  final List<ChallengeMember> members;
  final List<ChallengeCheckIn> checkIns;

  int get memberCount => members.length;

  static DateTime normalizeDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  bool hasCheckedInOn(String userId, DateTime day) {
    final DateTime target = normalizeDay(day);
    return checkIns.any(
      (ChallengeCheckIn c) =>
          c.userId == userId && c.completed && c.checkDate == target,
    );
  }

  List<ChallengeCheckIn> checkInsForDate(DateTime day) {
    final DateTime target = normalizeDay(day);
    return checkIns
        .where((ChallengeCheckIn c) => c.checkDate == target)
        .toList(growable: false);
  }

  /// Returns up to the most recent 7 past days (`check_date < today`) within
  /// `[startDate, min(yesterday, endDate)]` in newest-first order.
  List<DateTime> pastDaysToReveal({DateTime? now}) {
    final DateTime today = normalizeDay(now ?? DateTime.now());
    final DateTime yesterday = today.subtract(const Duration(days: 1));
    final DateTime start = normalizeDay(startDate);
    final DateTime end = normalizeDay(endDate);
    final DateTime upper = end.isBefore(yesterday) ? end : yesterday;
    if (upper.isBefore(start)) return const <DateTime>[];

    final List<DateTime> days = <DateTime>[];
    DateTime cursor = upper;
    while (!cursor.isBefore(start) && days.length < 7) {
      days.add(cursor);
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return days;
  }

  factory Challenge.fromJson(
    Map<String, dynamic> json, {
    List<ChallengeMember> members = const <ChallengeMember>[],
    List<ChallengeCheckIn> checkIns = const <ChallengeCheckIn>[],
  }) {
    return Challenge(
      id: json['id'] as String,
      title: json['title'] as String,
      inviteCode: json['invite_code'] as String,
      targetMinutes: (json['target_minutes'] as int?) ?? 0,
      startDate: ChallengeCheckIn.parseDateOnly(json['start_date'] as String),
      endDate: ChallengeCheckIn.parseDateOnly(json['end_date'] as String),
      isBlind: (json['is_blind'] as bool?) ?? false,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      members: members,
      checkIns: checkIns,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        title,
        inviteCode,
        targetMinutes,
        startDate,
        endDate,
        isBlind,
        createdBy,
        createdAt,
        members,
        checkIns,
      ];
}
