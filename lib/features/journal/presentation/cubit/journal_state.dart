import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';

sealed class JournalState extends Equatable {
  const JournalState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class JournalInitial extends JournalState {
  const JournalInitial();
}

final class JournalLoading extends JournalState {
  const JournalLoading();
}

final class JournalUnauthenticated extends JournalState {
  const JournalUnauthenticated();
}

final class JournalLoaded extends JournalState {
  const JournalLoaded({
    required this.entries,
    required this.selectedDate,
    this.isSaving = false,
    this.actionErrorMessage,
  });

  final List<JournalEntry> entries;
  final DateTime selectedDate;
  final bool isSaving;
  final String? actionErrorMessage;

  JournalEntry? get selectedEntry {
    final DateTime target = JournalEntry.normalizeDay(selectedDate);
    for (final JournalEntry entry in entries) {
      if (entry.entryDate == target) return entry;
    }
    return null;
  }

  JournalLoaded copyWith({
    List<JournalEntry>? entries,
    DateTime? selectedDate,
    bool? isSaving,
    String? actionErrorMessage,
    bool clearActionError = false,
  }) {
    return JournalLoaded(
      entries: entries ?? this.entries,
      selectedDate: selectedDate ?? this.selectedDate,
      isSaving: isSaving ?? this.isSaving,
      actionErrorMessage:
          clearActionError ? null : actionErrorMessage,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        entries,
        selectedDate,
        isSaving,
        actionErrorMessage,
      ];
}

final class JournalError extends JournalState {
  const JournalError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
