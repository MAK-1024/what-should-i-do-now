import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';
import 'package:wsidappp/features/journal/domain/repositories/notebook_repository.dart';
import 'package:wsidappp/features/journal/presentation/cubit/notebook_state.dart';

@injectable
class NotebookCubit extends Cubit<NotebookState> {
  NotebookCubit(this._repository) : super(const NotebookInitial());

  final NotebookRepository _repository;

  Future<void> loadPages() async {
    if (_repository.currentUserId == null) {
      emit(const NotebookUnauthenticated());
      return;
    }

    if (state is! NotebookLoaded) {
      emit(const NotebookLoading());
    }

    final Either<Failure, List<NotebookPage>> result =
        await _repository.fetchPages();
    if (isClosed) return;

    result.fold(
      (Failure failure) {
        if (failure is AuthFailure) {
          emit(const NotebookUnauthenticated());
        } else if (state is NotebookLoaded) {
          emit(
            (state as NotebookLoaded).copyWith(
              isSaving: false,
              isCreating: false,
              actionErrorMessage: failure.message,
            ),
          );
        } else {
          emit(NotebookError(failure.message));
        }
      },
      (List<NotebookPage> pages) {
        final int prevIndex =
            state is NotebookLoaded ? (state as NotebookLoaded).currentIndex : 0;
        final int clampedIndex = pages.isEmpty
            ? 0
            : prevIndex.clamp(0, pages.length - 1);
        emit(
          NotebookLoaded(
            pages: pages,
            currentIndex: clampedIndex,
          ),
        );
      },
    );
  }

  void setCurrentIndex(int index) {
    if (state is! NotebookLoaded) return;
    final NotebookLoaded current = state as NotebookLoaded;
    if (current.pages.isEmpty) return;
    final int clamped = index.clamp(0, current.pages.length - 1);
    if (clamped == current.currentIndex) return;
    emit(current.copyWith(currentIndex: clamped, clearActionError: true));
  }

  Future<int?> createNewPage({
    String title = '',
    String content = '',
  }) async {
    if (_repository.currentUserId == null) {
      emit(const NotebookUnauthenticated());
      return null;
    }

    if (state is NotebookLoaded) {
      emit(
        (state as NotebookLoaded).copyWith(
          isCreating: true,
          clearActionError: true,
        ),
      );
    }

    final Either<Failure, NotebookPage> result =
        await _repository.createNewPage(title: title, content: content);
    if (isClosed) return null;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return null;
      },
      (NotebookPage created) {
        final List<NotebookPage> existing = state is NotebookLoaded
            ? (state as NotebookLoaded).pages
            : const <NotebookPage>[];
        final List<NotebookPage> updated = <NotebookPage>[...existing, created];
        final int newIndex = updated.length - 1;
        emit(
          NotebookLoaded(
            pages: updated,
            currentIndex: newIndex,
          ),
        );
        return newIndex;
      },
    );
  }

  Future<bool> savePage({
    required String id,
    required String title,
    required String content,
  }) async {
    if (_repository.currentUserId == null) {
      emit(const NotebookUnauthenticated());
      return false;
    }

    if (state is NotebookLoaded) {
      final NotebookLoaded current = state as NotebookLoaded;
      final List<NotebookPage> optimistic = current.pages.map((NotebookPage p) {
        if (p.id != id) return p;
        return p.copyWith(
          title: title.trim(),
          content: content,
          updatedAt: DateTime.now(),
        );
      }).toList(growable: false);

      emit(
        current.copyWith(
          pages: optimistic,
          isSaving: true,
          clearActionError: true,
        ),
      );
    }

    final Either<Failure, NotebookPage> result = await _repository.updatePage(
      id: id,
      title: title,
      content: content,
    );
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (NotebookPage saved) {
        if (state is NotebookLoaded) {
          final NotebookLoaded current = state as NotebookLoaded;
          final List<NotebookPage> updated = current.pages
              .map((NotebookPage p) => p.id == saved.id ? saved : p)
              .toList(growable: false);
          emit(
            current.copyWith(
              pages: updated,
              isSaving: false,
              clearActionError: true,
            ),
          );
        }
        return true;
      },
    );
  }

  Future<bool> deletePage(String id) async {
    if (_repository.currentUserId == null) {
      emit(const NotebookUnauthenticated());
      return false;
    }

    if (state is NotebookLoaded) {
      emit(
        (state as NotebookLoaded).copyWith(
          isSaving: true,
          clearActionError: true,
        ),
      );
    }

    final Either<Failure, Unit> result = await _repository.deletePage(id);
    if (isClosed) return false;

    return result.fold(
      (Failure failure) {
        _emitActionError(failure.message);
        return false;
      },
      (_) {
        if (state is NotebookLoaded) {
          final NotebookLoaded current = state as NotebookLoaded;
          final List<NotebookPage> remaining = current.pages
              .where((NotebookPage p) => p.id != id)
              .toList(growable: false);
          final int nextIndex = remaining.isEmpty
              ? 0
              : current.currentIndex.clamp(0, remaining.length - 1);
          emit(
            NotebookLoaded(
              pages: remaining,
              currentIndex: nextIndex,
            ),
          );
        }
        return true;
      },
    );
  }

  void _emitActionError(String message) {
    if (state is NotebookLoaded) {
      emit(
        (state as NotebookLoaded).copyWith(
          isSaving: false,
          isCreating: false,
          actionErrorMessage: message,
        ),
      );
    } else {
      emit(NotebookError(message));
    }
  }
}
