import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';

sealed class NotebookState extends Equatable {
  const NotebookState();

  @override
  List<Object?> get props => <Object?>[];
}

class NotebookInitial extends NotebookState {
  const NotebookInitial();
}

class NotebookLoading extends NotebookState {
  const NotebookLoading();
}

class NotebookUnauthenticated extends NotebookState {
  const NotebookUnauthenticated();
}

class NotebookError extends NotebookState {
  const NotebookError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

class NotebookLoaded extends NotebookState {
  const NotebookLoaded({
    required this.pages,
    this.currentIndex = 0,
    this.isSaving = false,
    this.isCreating = false,
    this.actionErrorMessage,
  });

  final List<NotebookPage> pages;
  final int currentIndex;
  final bool isSaving;
  final bool isCreating;
  final String? actionErrorMessage;

  NotebookPage? get currentPage {
    if (pages.isEmpty || currentIndex < 0 || currentIndex >= pages.length) {
      return null;
    }
    return pages[currentIndex];
  }

  NotebookLoaded copyWith({
    List<NotebookPage>? pages,
    int? currentIndex,
    bool? isSaving,
    bool? isCreating,
    String? actionErrorMessage,
    bool clearActionError = false,
  }) {
    return NotebookLoaded(
      pages: pages ?? this.pages,
      currentIndex: currentIndex ?? this.currentIndex,
      isSaving: isSaving ?? this.isSaving,
      isCreating: isCreating ?? this.isCreating,
      actionErrorMessage: clearActionError
          ? null
          : (actionErrorMessage ?? this.actionErrorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        pages,
        currentIndex,
        isSaving,
        isCreating,
        actionErrorMessage,
      ];
}
