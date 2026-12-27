import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/challenges/domain/entities/challenge.dart';
import 'package:wsidappp/features/challenges/domain/repositories/challenges_repository.dart';
import 'package:wsidappp/features/challenges/presentation/cubit/challenges_state.dart';

@injectable
class ChallengesCubit extends Cubit<ChallengesState> {
  ChallengesCubit(this._repository) : super(const ChallengesInitial());

  final ChallengesRepository _repository;

  String? get currentUserId => _repository.currentUserId;

  Future<void> loadChallenges() async {
    if (_repository.currentUserId == null) {
      emit(const ChallengesUnauthenticated());
      return;
    }

    final bool hasData = state is ChallengesLoaded;
    if (!hasData) {
      emit(const ChallengesLoading());
    }

    final Either<Failure, List<Challenge>> result =
        await _repository.fetchMyChallenges();
    if (isClosed) return;

    result.fold(
      (Failure failure) {
        if (failure is AuthFailure) {
          emit(const ChallengesUnauthenticated());
        } else if (state is ChallengesLoaded) {
          emit(
            (state as ChallengesLoaded).copyWith(
              isBusy: false,
              actionErrorMessage: failure.message,
            ),
          );
        } else {
          emit(ChallengesError(failure.message));
        }
      },
      (List<Challenge> challenges) => emit(
        ChallengesLoaded(challenges: challenges),
      ),
    );
  }

  Future<bool> createChallenge({
    required String title,
    int targetMinutes = 0,
    required DateTime startDate,
    required DateTime endDate,
    bool isBlind = false,
  }) async {
    if (_repository.currentUserId == null) {
      emit(const ChallengesUnauthenticated());
      return false;
    }
    if (state is ChallengesLoaded) {
      emit((state as ChallengesLoaded).copyWith(isBusy: true, clearActionMessages: true));
    }

    final Either<Failure, Challenge> result = await _repository.createChallenge(
      title: title,
      targetMinutes: targetMinutes,
      startDate: startDate,
      endDate: endDate,
      isBlind: isBlind,
    );
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadChallenges();
        return true;
      },
    );
  }

  Future<bool> joinByCode(String code) async {
    if (_repository.currentUserId == null) {
      emit(const ChallengesUnauthenticated());
      return false;
    }
    if (state is ChallengesLoaded) {
      emit((state as ChallengesLoaded).copyWith(isBusy: true, clearActionMessages: true));
    }

    final Either<Failure, Challenge> result =
        await _repository.joinChallengeByCode(code);
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadChallenges();
        return true;
      },
    );
  }

  Future<bool> checkInToday(String challengeId) async {
    if (_repository.currentUserId == null) {
      emit(const ChallengesUnauthenticated());
      return false;
    }
    if (state is ChallengesLoaded) {
      emit((state as ChallengesLoaded).copyWith(isBusy: true, clearActionMessages: true));
    }

    final Either<Failure, ChallengeCheckIn> result =
        await _repository.checkInToday(challengeId);
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadChallenges();
        return true;
      },
    );
  }

  Future<bool> leaveChallenge(String challengeId) async {
    if (_repository.currentUserId == null) {
      emit(const ChallengesUnauthenticated());
      return false;
    }
    if (state is ChallengesLoaded) {
      emit(
        (state as ChallengesLoaded).copyWith(
          isBusy: true,
          clearActionMessages: true,
        ),
      );
    }

    final Either<Failure, Unit> result =
        await _repository.leaveChallenge(challengeId);
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadChallenges();
        return true;
      },
    );
  }

  Future<bool> deleteChallenge(String challengeId) async {
    if (_repository.currentUserId == null) {
      emit(const ChallengesUnauthenticated());
      return false;
    }
    if (state is ChallengesLoaded) {
      emit(
        (state as ChallengesLoaded).copyWith(
          isBusy: true,
          clearActionMessages: true,
        ),
      );
    }

    final Either<Failure, Unit> result =
        await _repository.deleteChallenge(challengeId);
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadChallenges();
        return true;
      },
    );
  }

  void clearActionMessages() {
    if (state is ChallengesLoaded) {
      emit((state as ChallengesLoaded).copyWith(clearActionMessages: true));
    }
  }

  void _emitActionError(String message) {
    if (state is ChallengesLoaded) {
      emit(
        (state as ChallengesLoaded).copyWith(
          isBusy: false,
          actionErrorMessage: message,
        ),
      );
    } else {
      emit(ChallengesError(message));
    }
  }
}
