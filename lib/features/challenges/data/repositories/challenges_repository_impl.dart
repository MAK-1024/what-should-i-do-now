import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/challenges/domain/entities/challenge.dart';
import 'package:wsidappp/features/challenges/domain/repositories/challenges_repository.dart';

@LazySingleton(as: ChallengesRepository)
class ChallengesRepositoryImpl implements ChallengesRepository {
  ChallengesRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;
  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _random = Random.secure();

  String _resolveDisplayName(User user) {
    final Map<String, dynamic>? meta = user.userMetadata;
    final String? fullName = (meta?['full_name'] as String?)?.trim();
    if (fullName != null && fullName.isNotEmpty) return fullName;

    final String? name = (meta?['name'] as String?)?.trim();
    if (name != null && name.isNotEmpty) return name;

    final String? email = user.email?.trim();
    if (email != null && email.contains('@')) {
      final String prefix = email.split('@').first.trim();
      if (prefix.isNotEmpty) return prefix;
    }

    return 'Member';
  }

  @override
  String? get currentUserId => _supabase.auth.currentUser?.id;

  String _generateInviteCode() {
    return List<String>.generate(
      6,
      (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
    ).join();
  }

  String _generateUuidV4() {
    final List<int> bytes =
        List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final String h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20, 32)}';
  }

  @override
  Future<Either<Failure, List<Challenge>>> fetchMyChallenges() async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final List<dynamic> myMemberships = await _supabase
          .from(SupabaseTables.challengeMembers)
          .select('challenge_id')
          .eq('user_id', user.id);

      final List<String> challengeIds = myMemberships
          .map((dynamic row) => (row as Map<String, dynamic>)['challenge_id'])
          .whereType<String>()
          .toSet()
          .toList(growable: false);

      if (challengeIds.isEmpty) {
        return right(const <Challenge>[]);
      }

      final List<dynamic> challengeRows = await _supabase
          .from(SupabaseTables.challenges)
          .select()
          .inFilter('id', challengeIds)
          .order('created_at', ascending: false);

      final List<dynamic> memberRows = await _supabase
          .from(SupabaseTables.challengeMembers)
          .select()
          .inFilter('challenge_id', challengeIds);

      final List<dynamic> checkInRows = await _supabase
          .from(SupabaseTables.challengeCheckins)
          .select()
          .inFilter('challenge_id', challengeIds)
          .order('check_date', ascending: false);

      final Map<String, String> displayNames =
          await _fetchMemberDisplayNames(memberRows);

      final Map<String, List<ChallengeMember>> membersByChallenge =
          <String, List<ChallengeMember>>{};
      for (final dynamic raw in memberRows) {
        final Map<String, dynamic> map = raw as Map<String, dynamic>;
        final String cId = map['challenge_id'] as String;
        final String uId = map['user_id'] as String;
        membersByChallenge.putIfAbsent(cId, () => <ChallengeMember>[]).add(
              ChallengeMember.fromJson(map, displayName: displayNames[uId]),
            );
      }

      final Map<String, List<ChallengeCheckIn>> checkInsByChallenge =
          <String, List<ChallengeCheckIn>>{};
      for (final dynamic raw in checkInRows) {
        final Map<String, dynamic> map = raw as Map<String, dynamic>;
        final String cId = map['challenge_id'] as String;
        checkInsByChallenge
            .putIfAbsent(cId, () => <ChallengeCheckIn>[])
            .add(ChallengeCheckIn.fromJson(map));
      }

      final List<Challenge> challenges = challengeRows.map((dynamic raw) {
        final Map<String, dynamic> map = raw as Map<String, dynamic>;
        final String id = map['id'] as String;
        return Challenge.fromJson(
          map,
          members: membersByChallenge[id] ?? const <ChallengeMember>[],
          checkIns: checkInsByChallenge[id] ?? const <ChallengeCheckIn>[],
        );
      }).toList(growable: false);

      return right(challenges);
    } catch (e) {
      debugPrint('ChallengesRepositoryImpl.fetchMyChallenges error: $e');
      return left(handleSupabaseError(e));
    }
  }

  Future<Map<String, String>> _fetchMemberDisplayNames(
    List<dynamic> memberRows,
  ) async {
    try {
      final List<String> userIds = memberRows
          .map((dynamic r) => (r as Map<String, dynamic>)['user_id'])
          .whereType<String>()
          .toSet()
          .toList(growable: false);
      if (userIds.isEmpty) return const <String, String>{};
      final List<dynamic> profileRows = await _supabase
          .from(SupabaseTables.profiles)
          .select('id, display_name')
          .inFilter('id', userIds);
      return <String, String>{
        for (final dynamic raw in profileRows)
          if ((raw as Map<String, dynamic>)['display_name'] is String &&
              (raw['display_name'] as String).trim().isNotEmpty)
            raw['id'] as String: (raw['display_name'] as String).trim(),
      };
    } catch (_) {
      return const <String, String>{};
    }
  }

  @override
  Future<Either<Failure, Challenge>> createChallenge({
    required String title,
    int targetMinutes = 0,
    required DateTime startDate,
    required DateTime endDate,
    bool isBlind = false,
  }) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final String challengeId = _generateUuidV4();
      final String inviteCode = _generateInviteCode();
      final DateTime startOnly = Challenge.normalizeDay(startDate);
      final DateTime endOnly = Challenge.normalizeDay(endDate);
      final int safeMinutes = targetMinutes < 0 ? 0 : targetMinutes;

      await _supabase.from(SupabaseTables.challenges).insert(<String, dynamic>{
        'id': challengeId,
        'title': title.trim(),
        'invite_code': inviteCode,
        'target_minutes': safeMinutes,
        'start_date': ChallengeCheckIn.formatDateOnly(startOnly),
        'end_date': ChallengeCheckIn.formatDateOnly(endOnly),
        'is_blind': isBlind,
        'created_by': user.id,
      });

      final String displayName = _resolveDisplayName(user);
      await _supabase.from(SupabaseTables.challengeMembers).insert(
        <String, dynamic>{
          'challenge_id': challengeId,
          'user_id': user.id,
          'display_name': displayName,
        },
      );

      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.challenges)
          .select()
          .eq('id', challengeId)
          .maybeSingle();

      final ChallengeMember creatorMember = ChallengeMember(
        id: 'local-$challengeId-${user.id}',
        challengeId: challengeId,
        userId: user.id,
        joinedAt: DateTime.now(),
        displayName: displayName,
      );

      if (row != null) {
        return right(
          Challenge.fromJson(row, members: <ChallengeMember>[creatorMember]),
        );
      }

      return right(
        Challenge(
          id: challengeId,
          title: title.trim(),
          inviteCode: inviteCode,
          targetMinutes: safeMinutes,
          startDate: startOnly,
          endDate: endOnly,
          isBlind: isBlind,
          createdBy: user.id,
          createdAt: DateTime.now(),
          members: <ChallengeMember>[creatorMember],
        ),
      );
    } catch (e) {
      debugPrint('ChallengesRepositoryImpl.createChallenge error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Challenge>> joinChallengeByCode(String code) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final String normalized = code.trim().toUpperCase();
      if (normalized.length != 6) {
        return left(
          const ValidationFailure(message: 'Invite code must be 6 characters.'),
        );
      }

      final Map<String, dynamic>? challengeRow = await _supabase
          .from(SupabaseTables.challenges)
          .select()
          .ilike('invite_code', normalized)
          .maybeSingle();

      if (challengeRow == null) {
        return left(
          const ServerFailure(message: 'No challenge found with that code.'),
        );
      }

      final String challengeId = challengeRow['id'] as String;
      final Map<String, dynamic>? existing = await _supabase
          .from(SupabaseTables.challengeMembers)
          .select('id')
          .eq('challenge_id', challengeId)
          .eq('user_id', user.id)
          .maybeSingle();

      if (existing != null) {
        return left(
          const ValidationFailure(
            message: 'You have already joined this challenge.',
          ),
        );
      }

      final String displayName = _resolveDisplayName(user);
      await _supabase.from(SupabaseTables.challengeMembers).insert(
        <String, dynamic>{
          'challenge_id': challengeId,
          'user_id': user.id,
          'display_name': displayName,
        },
      );

      final List<dynamic> memberRows = await _supabase
          .from(SupabaseTables.challengeMembers)
          .select()
          .eq('challenge_id', challengeId);

      final List<ChallengeMember> members = memberRows
          .map((dynamic r) => ChallengeMember.fromJson(r as Map<String, dynamic>))
          .toList(growable: false);

      return right(Challenge.fromJson(challengeRow, members: members));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, ChallengeCheckIn>> checkInToday(
    String challengeId,
  ) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final String todayStr = ChallengeCheckIn.formatDateOnly(DateTime.now());
      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.challengeCheckins)
          .upsert(
            <String, dynamic>{
              'challenge_id': challengeId,
              'user_id': user.id,
              'check_date': todayStr,
              'completed': true,
            },
            onConflict: 'challenge_id,user_id,check_date',
          )
          .select()
          .maybeSingle();

      if (row == null) {
        return left(const ServerFailure(message: 'Failed to check in today.'));
      }

      return right(ChallengeCheckIn.fromJson(row));
    } catch (e) {
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> leaveChallenge(String challengeId) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      await _supabase
          .from(SupabaseTables.challengeMembers)
          .delete()
          .eq('challenge_id', challengeId)
          .eq('user_id', user.id);

      return right(unit);
    } catch (e) {
      debugPrint('ChallengesRepositoryImpl.leaveChallenge error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteChallenge(String challengeId) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      await _supabase
          .from(SupabaseTables.challenges)
          .delete()
          .eq('id', challengeId)
          .eq('created_by', user.id);

      return right(unit);
    } catch (e) {
      debugPrint('ChallengesRepositoryImpl.deleteChallenge error: $e');
      return left(handleSupabaseError(e));
    }
  }
}
