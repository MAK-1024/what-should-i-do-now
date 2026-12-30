import 'package:flutter_test/flutter_test.dart';
import 'package:wsidappp/features/planner/domain/entities/time_block.dart';

void main() {
  group('TimeBlock helpers & serialization', () {
    test('formatMinuteOfDay formats morning, afternoon, wind-down, and midnight', () {
      expect(TimeBlock.formatMinuteOfDay(360), '06:00 AM');
      expect(TimeBlock.formatMinuteOfDay(780), '01:00 PM');
      expect(TimeBlock.formatMinuteOfDay(1410), '11:30 PM');
      expect(TimeBlock.formatMinuteOfDay(1440), '12:00 AM');
    });

    test('snapToHalfHour snaps to nearest 30-minute slot within timeline bounds', () {
      expect(TimeBlock.snapToHalfHour(370), 360); // 06:10 -> 06:00
      expect(TimeBlock.snapToHalfHour(380), 390); // 06:20 -> 06:30
      expect(TimeBlock.snapToHalfHour(100), 360); // clamped to min 06:00
      expect(TimeBlock.snapToHalfHour(1500), 1410); // clamped to max 23:30
    });

    test('overlaps detects overlapping vs adjacent time blocks', () {
      final DateTime day = DateTime(2026, 12, 30);
      final TimeBlock a = TimeBlock(
        id: '1',
        userId: 'u1',
        blockDate: day,
        title: 'Block A',
        blockType: TimeBlockType.task,
        startMinute: 540, // 09:00
        durationMinutes: 60, // ends 10:00
      );
      final TimeBlock bOverlapping = TimeBlock(
        id: '2',
        userId: 'u1',
        blockDate: day,
        title: 'Block B',
        blockType: TimeBlockType.habit,
        startMinute: 570, // 09:30
        durationMinutes: 30,
      );
      final TimeBlock cAdjacent = TimeBlock(
        id: '3',
        userId: 'u1',
        blockDate: day,
        title: 'Block C',
        blockType: TimeBlockType.focus,
        startMinute: 600, // 10:00
        durationMinutes: 30,
      );

      expect(TimeBlock.overlaps(a, bOverlapping), isTrue);
      expect(TimeBlock.overlaps(a, cAdjacent), isFalse);
    });

    test('toJson and fromJson round-trip cleanly', () {
      final TimeBlock original = TimeBlock(
        id: 'tb-1',
        userId: 'u1',
        blockDate: DateTime(2026, 12, 30),
        title: 'Deep Focus',
        blockType: TimeBlockType.focus,
        sourceId: 'task-42',
        startMinute: 600,
        durationMinutes: 45,
        isCompleted: true,
      );

      final TimeBlock restored = TimeBlock.fromJson(original.toJson());
      expect(restored, equals(original));
    });
  });
}
