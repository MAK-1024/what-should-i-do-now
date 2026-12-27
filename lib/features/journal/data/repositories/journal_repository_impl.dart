import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';
import 'package:wsidappp/features/journal/domain/repositories/journal_repository.dart';

@LazySingleton(as: JournalRepository)
class JournalRepositoryImpl implements JournalRepository {
  JournalRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  @override
  String? get currentUserId => _supabase.auth.currentUser?.id;

  @override
  Future<Either<Failure, List<JournalEntry>>> fetchEntries() async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final List<dynamic> rows = await _supabase
          .from(SupabaseTables.journalEntries)
          .select()
          .eq('user_id', user.id)
          .order('entry_date', ascending: false);

      return right(
        rows
            .map((dynamic r) => JournalEntry.fromJson(r as Map<String, dynamic>))
            .toList(growable: false),
      );
    } catch (e) {
      debugPrint('JournalRepositoryImpl.fetchEntries error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, JournalEntry?>> getEntryForDate(DateTime date) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final String dateStr = JournalEntry.formatDateOnly(date);
      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.journalEntries)
          .select()
          .eq('user_id', user.id)
          .eq('entry_date', dateStr)
          .maybeSingle();

      if (row == null) return right(null);
      return right(JournalEntry.fromJson(row));
    } catch (e) {
      debugPrint('JournalRepositoryImpl.getEntryForDate error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, JournalEntry>> upsertEntry({
    required DateTime date,
    required String didWell,
    required String failedBecause,
    required String fixTomorrow,
  }) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final String dateStr = JournalEntry.formatDateOnly(date);
      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.journalEntries)
          .upsert(
            <String, dynamic>{
              'user_id': user.id,
              'entry_date': dateStr,
              'did_well': didWell.trim(),
              'failed_because': failedBecause.trim(),
              'fix_tomorrow': fixTomorrow.trim(),
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            },
            onConflict: 'user_id,entry_date',
          )
          .select()
          .maybeSingle();

      if (row == null) {
        return left(const ServerFailure(message: 'Failed to save journal entry.'));
      }
      return right(JournalEntry.fromJson(row));
    } catch (e) {
      debugPrint('JournalRepositoryImpl.upsertEntry error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteEntry(String id) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      await _supabase
          .from(SupabaseTables.journalEntries)
          .delete()
          .eq('id', id)
          .eq('user_id', user.id);

      return right(unit);
    } catch (e) {
      debugPrint('JournalRepositoryImpl.deleteEntry error: $e');
      return left(handleSupabaseError(e));
    }
  }
}
