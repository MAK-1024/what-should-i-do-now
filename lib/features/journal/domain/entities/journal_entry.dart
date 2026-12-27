import 'package:equatable/equatable.dart';

/// A single daily reflection entry from `public.journal_entries`.
class JournalEntry extends Equatable {
  const JournalEntry({
    required this.id,
    required this.userId,
    required this.entryDate,
    required this.didWell,
    required this.failedBecause,
    required this.fixTomorrow,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;

  /// Normalized local calendar date (`yyyy-MM-dd`).
  final DateTime entryDate;
  final String didWell;
  final String failedBecause;
  final String fixTomorrow;
  final DateTime createdAt;
  final DateTime updatedAt;

  static DateTime normalizeDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime parseDateOnly(String raw) {
    final DateTime parsed = DateTime.parse(raw);
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static String formatDateOnly(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      entryDate: parseDateOnly(json['entry_date'] as String),
      didWell: (json['did_well'] as String?) ?? '',
      failedBecause: (json['failed_because'] as String?) ?? '',
      fixTomorrow: (json['fix_tomorrow'] as String?) ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        entryDate,
        didWell,
        failedBecause,
        fixTomorrow,
        createdAt,
        updatedAt,
      ];
}
