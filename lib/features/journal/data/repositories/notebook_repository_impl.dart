import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/errors/supabase_error_handler.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';
import 'package:wsidappp/features/journal/domain/repositories/notebook_repository.dart';

@LazySingleton(as: NotebookRepository)
class NotebookRepositoryImpl implements NotebookRepository {
  NotebookRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  @override
  String? get currentUserId => _supabase.auth.currentUser?.id;

  @override
  Future<Either<Failure, List<NotebookPage>>> fetchPages() async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final List<dynamic> rows = await _supabase
          .from(SupabaseTables.notebookPages)
          .select()
          .eq('user_id', user.id)
          .order('page_number', ascending: true);

      return right(
        rows
            .map((dynamic r) => NotebookPage.fromJson(r as Map<String, dynamic>))
            .toList(growable: false),
      );
    } catch (e) {
      debugPrint('NotebookRepositoryImpl.fetchPages error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, NotebookPage>> createNewPage({
    String title = '',
    String content = '',
  }) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final Map<String, dynamic>? maxRow = await _supabase
          .from(SupabaseTables.notebookPages)
          .select('page_number')
          .eq('user_id', user.id)
          .order('page_number', ascending: false)
          .limit(1)
          .maybeSingle();

      final int maxPageNumber = (maxRow?['page_number'] as num?)?.toInt() ?? 0;
      final int nextPageNumber = maxPageNumber + 1;

      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.notebookPages)
          .insert(<String, dynamic>{
            'user_id': user.id,
            'page_number': nextPageNumber,
            'title': title.trim(),
            'content': content,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .select()
          .maybeSingle();

      if (row == null) {
        return left(const ServerFailure(message: 'Failed to create notebook page.'));
      }
      return right(NotebookPage.fromJson(row));
    } catch (e) {
      debugPrint('NotebookRepositoryImpl.createNewPage error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, NotebookPage>> updatePage({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.notebookPages)
          .update(<String, dynamic>{
            'title': title.trim(),
            'content': content,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id)
          .eq('user_id', user.id)
          .select()
          .maybeSingle();

      if (row == null) {
        return left(const ServerFailure(message: 'Failed to update notebook page.'));
      }
      return right(NotebookPage.fromJson(row));
    } catch (e) {
      debugPrint('NotebookRepositoryImpl.updatePage error: $e');
      return left(handleSupabaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deletePage(String id) async {
    try {
      final User? user = _supabase.auth.currentUser;
      if (user == null) {
        return left(const AuthFailure(message: 'Please sign in to continue.'));
      }

      await _supabase
          .from(SupabaseTables.notebookPages)
          .delete()
          .eq('id', id)
          .eq('user_id', user.id);

      return right(unit);
    } catch (e) {
      debugPrint('NotebookRepositoryImpl.deletePage error: $e');
      return left(handleSupabaseError(e));
    }
  }
}
