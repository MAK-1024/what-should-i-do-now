import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';
import 'package:wsidappp/features/journal/domain/repositories/journal_repository.dart';
import 'package:wsidappp/features/journal/presentation/cubit/journal_state.dart';

@injectable
class JournalCubit extends Cubit<JournalState> {
  JournalCubit(this._repository) : super(const JournalInitial());

  final JournalRepository _repository;

  Future<void> loadEntries({DateTime? selectDate}) async {
    if (_repository.currentUserId == null) {
      emit(const JournalUnauthenticated());
      return;
    }

    final DateTime targetDate = JournalEntry.normalizeDay(
      selectDate ??
          (state is JournalLoaded
              ? (state as JournalLoaded).selectedDate
              : DateTime.now()),
    );

    if (state is! JournalLoaded) {
      emit(const JournalLoading());
    }

    final Either<Failure, List<JournalEntry>> result =
        await _repository.fetchEntries();
    if (isClosed) return;

    result.fold(
      (Failure failure) {
        if (failure is AuthFailure) {
          emit(const JournalUnauthenticated());
        } else if (state is JournalLoaded) {
          emit(
            (state as JournalLoaded).copyWith(
              isSaving: false,
              actionErrorMessage: failure.message,
            ),
          );
        } else {
          emit(JournalError(failure.message));
        }
      },
      (List<JournalEntry> entries) => emit(
        JournalLoaded(
          entries: entries,
          selectedDate: targetDate,
        ),
      ),
    );
  }

  void selectDate(DateTime date) {
    if (state is JournalLoaded) {
      emit(
        (state as JournalLoaded).copyWith(
          selectedDate: JournalEntry.normalizeDay(date),
          clearActionError: true,
        ),
      );
    }
  }

  Future<bool> saveEntry({
    required DateTime date,
    required String didWell,
    required String failedBecause,
    required String fixTomorrow,
  }) async {
    if (_repository.currentUserId == null) {
      emit(const JournalUnauthenticated());
      return false;
    }
    if (state is JournalLoaded) {
      emit(
        (state as JournalLoaded).copyWith(
          isSaving: true,
          clearActionError: true,
        ),
      );
    }

    final Either<Failure, JournalEntry> result = await _repository.upsertEntry(
      date: date,
      didWell: didWell,
      failedBecause: failedBecause,
      fixTomorrow: fixTomorrow,
    );
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadEntries(selectDate: date);
        return true;
      },
    );
  }

  Future<bool> deleteEntry(String id) async {
    if (_repository.currentUserId == null) {
      emit(const JournalUnauthenticated());
      return false;
    }
    if (state is JournalLoaded) {
      emit(
        (state as JournalLoaded).copyWith(
          isSaving: true,
          clearActionError: true,
        ),
      );
    }

    final Either<Failure, Unit> result = await _repository.deleteEntry(id);
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) async {
        await loadEntries();
        return true;
      },
    );
  }

  void clearActionError() {
    if (state is JournalLoaded) {
      emit((state as JournalLoaded).copyWith(clearActionError: true));
    }
  }

  void _emitActionError(String message) {
    if (state is JournalLoaded) {
      emit(
        (state as JournalLoaded).copyWith(
          isSaving: false,
          actionErrorMessage: message,
        ),
      );
    } else {
      emit(JournalError(message));
    }
  }
}
