import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/features/planner/domain/entities/time_block.dart';
import 'package:wsidappp/features/planner/domain/repositories/planner_repository.dart';
import 'package:wsidappp/features/planner/presentation/cubit/planner_state.dart';

@injectable
class PlannerCubit extends Cubit<PlannerState> {
  PlannerCubit(this._repository) : super(const PlannerInitial());

  final PlannerRepository _repository;

  Future<void> loadDate([DateTime? date]) async {
    final DateTime target = TimeBlock.normalizeDay(
      date ??
          (state is PlannerLoaded
              ? (state as PlannerLoaded).selectedDate
              : DateTime.now()),
    );
    if (state is! PlannerLoaded) {
      emit(const PlannerLoading());
    }

    final List<TimeBlock> blocks = await _repository.fetchBlocksForDate(target);
    if (isClosed) return;

    emit(
      PlannerLoaded(
        selectedDate: target,
        blocks: blocks,
        windDownMinute: _repository.getWindDownMinute(),
      ),
    );
  }

  Future<void> selectDate(DateTime date) => loadDate(date);

  static String _generateUuidV4() {
    final math.Random rng = math.Random.secure();
    final List<int> bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    String hex(int b) => b.toRadixString(16).padLeft(2, '0');
    final String h = bytes.map(hex).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20, 32)}';
  }

  Future<void> addBlock({
    required String title,
    required TimeBlockType blockType,
    String? sourceId,
    required int startMinute,
    int durationMinutes = 30,
  }) async {
    if (state is! PlannerLoaded) return;
    final PlannerLoaded current = state as PlannerLoaded;
    final int snapped = TimeBlock.snapToHalfHour(startMinute);
    final TimeBlock draft = TimeBlock(
      id: _generateUuidV4(),
      userId: _repository.currentUserIdOrLocal,
      blockDate: current.selectedDate,
      title: title.trim(),
      blockType: blockType,
      sourceId: sourceId,
      startMinute: snapped,
      durationMinutes: durationMinutes.clamp(15, 240),
    );

    final List<TimeBlock> optimistic = <TimeBlock>[...current.blocks, draft]
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    emit(current.copyWith(blocks: optimistic, isSaving: true));

    final TimeBlock saved = await _repository.saveBlock(draft);
    if (isClosed || state is! PlannerLoaded) return;
    final PlannerLoaded latest = state as PlannerLoaded;
    final List<TimeBlock> updated = latest.blocks
        .map((TimeBlock b) => b.id == draft.id ? saved : b)
        .toList(growable: false);
    emit(latest.copyWith(blocks: updated, isSaving: false));
  }

  Future<void> moveBlock(String id, int newStartMinute) async {
    if (state is! PlannerLoaded) return;
    final PlannerLoaded current = state as PlannerLoaded;
    final int idx = current.blocks.indexWhere((TimeBlock b) => b.id == id);
    if (idx < 0) return;

    final int snapped = TimeBlock.snapToHalfHour(
      newStartMinute,
      maxMinute: TimeBlock.timelineEndMinute - 30,
    );
    final TimeBlock updatedBlock =
        current.blocks[idx].copyWith(startMinute: snapped);
    final List<TimeBlock> optimistic = current.blocks
        .map((TimeBlock b) => b.id == id ? updatedBlock : b)
        .toList(growable: true)
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));

    emit(current.copyWith(blocks: optimistic, isSaving: true));
    await _repository.saveBlock(updatedBlock);
    if (isClosed || state is! PlannerLoaded) return;
    emit((state as PlannerLoaded).copyWith(isSaving: false));
  }

  Future<void> toggleComplete(String id) async {
    if (state is! PlannerLoaded) return;
    final PlannerLoaded current = state as PlannerLoaded;
    final int idx = current.blocks.indexWhere((TimeBlock b) => b.id == id);
    if (idx < 0) return;

    final TimeBlock toggled = current.blocks[idx]
        .copyWith(isCompleted: !current.blocks[idx].isCompleted);
    final List<TimeBlock> optimistic = current.blocks
        .map((TimeBlock b) => b.id == id ? toggled : b)
        .toList(growable: false);

    emit(current.copyWith(blocks: optimistic, isSaving: true));
    await _repository.saveBlock(toggled);
    if (isClosed || state is! PlannerLoaded) return;
    emit((state as PlannerLoaded).copyWith(isSaving: false));
  }

  Future<void> updateBlock(
    String id, {
    required String title,
    required int durationMinutes,
  }) async {
    if (state is! PlannerLoaded) return;
    final PlannerLoaded current = state as PlannerLoaded;
    final int idx = current.blocks.indexWhere((TimeBlock b) => b.id == id);
    if (idx < 0) return;

    final TimeBlock edited = current.blocks[idx].copyWith(
      title: title.trim(),
      durationMinutes: durationMinutes.clamp(15, 240),
    );
    final List<TimeBlock> optimistic = current.blocks
        .map((TimeBlock b) => b.id == id ? edited : b)
        .toList(growable: false);

    emit(current.copyWith(blocks: optimistic, isSaving: true));
    await _repository.saveBlock(edited);
    if (isClosed || state is! PlannerLoaded) return;
    emit((state as PlannerLoaded).copyWith(isSaving: false));
  }

  Future<void> removeBlock(String id) async {
    if (state is! PlannerLoaded) return;
    final PlannerLoaded current = state as PlannerLoaded;
    final List<TimeBlock> remaining = current.blocks
        .where((TimeBlock b) => b.id != id)
        .toList(growable: false);

    emit(current.copyWith(blocks: remaining, isSaving: true));
    await _repository.deleteBlock(id, current.selectedDate);
    if (isClosed || state is! PlannerLoaded) return;
    emit((state as PlannerLoaded).copyWith(isSaving: false));
  }

  Future<void> setWindDownMinute(int minute) async {
    await _repository.setWindDownMinute(minute);
    if (isClosed || state is! PlannerLoaded) return;
    emit(
      (state as PlannerLoaded).copyWith(
        windDownMinute: _repository.getWindDownMinute(),
      ),
    );
  }
}
