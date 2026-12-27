import 'package:fpdart/fpdart.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';

abstract interface class NotebookRepository {
  String? get currentUserId;

  Future<Either<Failure, List<NotebookPage>>> fetchPages();

  Future<Either<Failure, NotebookPage>> createNewPage({
    String title = '',
    String content = '',
  });

  Future<Either<Failure, NotebookPage>> updatePage({
    required String id,
    required String title,
    required String content,
  });

  Future<Either<Failure, Unit>> deletePage(String id);
}
