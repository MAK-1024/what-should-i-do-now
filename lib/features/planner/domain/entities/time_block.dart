import 'package:equatable/equatable.dart';

enum TimeBlockType {
  task,
  habit,
  focus;

  String get dbValue => name;

  static TimeBlockType fromString(String? raw) {
    return switch (raw?.toLowerCase()) {
      'habit' => TimeBlockType.habit,
      'focus' => TimeBlockType.focus,
      _ => TimeBlockType.task,
    };
  }
}

/// Domain entity representing a scheduled block on the Daily Planner timeline.
class TimeBlock extends Equatable {
  const TimeBlock({
    required this.id,
    required this.userId,
    required this.blockDate,
    required this.title,
    required this.blockType,
    this.sourceId,
    required this.startMinute,
    required this.durationMinutes,
    this.isCompleted = false,
  });

  static const int timelineStartMinute = 6 * 60; // 06:00 AM (360)
  static const int timelineEndMinute = 24 * 60; // 12:00 AM (1440)
  static const int defaultWindDownMinute = 23 * 60 + 30; // 11:30 PM (1410)

  final String id;
  final String userId;
  final DateTime blockDate;
  final String title;
  final TimeBlockType blockType;
  final String? sourceId;
  final int startMinute;
  final int durationMinutes;
  final bool isCompleted;

  int get endMinute => startMinute + durationMinutes;

  /// Snaps [rawMinute] to the nearest 30-minute increment within timeline bounds.
  static int snapToHalfHour(
    int rawMinute, {
    int minMinute = timelineStartMinute,
    int maxMinute = timelineEndMinute - 30,
  }) {
    final int snapped = ((rawMinute / 30.0).round() * 30);
    return snapped.clamp(minMinute, maxMinute);
  }

  /// Formats minute-of-day (0..1440) as `HH:MM AM/PM`.
  static String formatMinuteOfDay(int minute) {
    final int clamped = minute.clamp(0, 1440);
    final int totalHour = (clamped ~/ 60) % 24;
    final int min = clamped % 60;
    final int h12 = totalHour % 12 == 0 ? 12 : totalHour % 12;
    final String period = totalHour >= 12 ? 'PM' : 'AM';
    return '${h12.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')} $period';
  }

  /// Returns `true` if time intervals `[a.startMinute, a.endMinute)` and
  /// `[b.startMinute, b.endMinute)` overlap.
  static bool overlaps(TimeBlock a, TimeBlock b) {
    return a.startMinute < b.endMinute && b.startMinute < a.endMinute;
  }

  static DateTime normalizeDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String formatDateOnly(DateTime date) {
    final DateTime d = normalizeDay(date);
    final String y = d.year.toString().padLeft(4, '0');
    final String m = d.month.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static DateTime parseDateOnly(String raw) {
    final DateTime? parsed = DateTime.tryParse(raw);
    if (parsed == null) return normalizeDay(DateTime.now());
    return normalizeDay(parsed);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'user_id': userId,
        'block_date': formatDateOnly(blockDate),
        'title': title,
        'block_type': blockType.dbValue,
        'source_id': sourceId,
        'start_minute': startMinute,
        'duration_minutes': durationMinutes,
        'is_completed': isCompleted,
      };

  factory TimeBlock.fromJson(Map<String, dynamic> json) {
    return TimeBlock(
      id: (json['id'] as String?) ?? '',
      userId: (json['user_id'] as String?) ?? '',
      blockDate: parseDateOnly((json['block_date'] as String?) ?? ''),
      title: (json['title'] as String?) ?? '',
      blockType: TimeBlockType.fromString(json['block_type'] as String?),
      sourceId: json['source_id'] as String?,
      startMinute: (json['start_minute'] as num?)?.toInt() ?? timelineStartMinute,
      durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 30,
      isCompleted: json['is_completed'] == true,
    );
  }

  TimeBlock copyWith({
    String? id,
    String? userId,
    DateTime? blockDate,
    String? title,
    TimeBlockType? blockType,
    String? sourceId,
    int? startMinute,
    int? durationMinutes,
    bool? isCompleted,
  }) {
    return TimeBlock(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      blockDate: blockDate ?? this.blockDate,
      title: title ?? this.title,
      blockType: blockType ?? this.blockType,
      sourceId: sourceId ?? this.sourceId,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        userId,
        blockDate,
        title,
        blockType,
        sourceId,
        startMinute,
        durationMinutes,
        isCompleted,
      ];
}
