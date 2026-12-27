import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/challenges/domain/entities/challenge.dart';

abstract interface class ChallengesRepository {
  String? get currentUserId;

  Future<Either<Failure, List<Challenge>>> fetchMyChallenges();

  Future<Either<Failure, Challenge>> createChallenge({
    required String title,
    int targetMinutes = 0,
    required DateTime startDate,
    required DateTime endDate,
    bool isBlind = false,
  });

  Future<Either<Failure, Challenge>> joinChallengeByCode(String code);

  Future<Either<Failure, ChallengeCheckIn>> checkInToday(String challengeId);

  Future<Either<Failure, Unit>> leaveChallenge(String challengeId);

  Future<Either<Failure, Unit>> deleteChallenge(String challengeId);
}
