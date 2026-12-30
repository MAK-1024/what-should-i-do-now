import 'package:wsidappp/features/planner/domain/entities/time_block.dart';

abstract interface class PlannerRepository {
  String get currentUserIdOrLocal;

  Future<List<TimeBlock>> fetchBlocksForDate(DateTime date);

  Future<TimeBlock> saveBlock(TimeBlock block);

  Future<void> deleteBlock(String id, DateTime date);

  int getWindDownMinute();

  Future<void> setWindDownMinute(int minute);
}
