import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';

abstract interface class JournalRepository {
  String? get currentUserId;

  Future<Either<Failure, List<JournalEntry>>> fetchEntries();

  Future<Either<Failure, JournalEntry?>> getEntryForDate(DateTime date);

  Future<Either<Failure, JournalEntry>> upsertEntry({
    required DateTime date,
    required String didWell,
    required String failedBecause,
    required String fixTomorrow,
  });

  Future<Either<Failure, Unit>> deleteEntry(String id);
}
