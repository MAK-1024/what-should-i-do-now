import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/planner/domain/entities/time_block.dart';

sealed class PlannerState extends Equatable {
  const PlannerState();

  @override
  List<Object?> get props => <Object?>[];
}

class PlannerInitial extends PlannerState {
  const PlannerInitial();
}

class PlannerLoading extends PlannerState {
  const PlannerLoading();
}

class PlannerLoaded extends PlannerState {
  const PlannerLoaded({
    required this.selectedDate,
    required this.blocks,
    required this.windDownMinute,
    this.isSaving = false,
  });

  final DateTime selectedDate;
  final List<TimeBlock> blocks;
  final int windDownMinute;
  final bool isSaving;

  PlannerLoaded copyWith({
    DateTime? selectedDate,
    List<TimeBlock>? blocks,
    int? windDownMinute,
    bool? isSaving,
  }) {
    return PlannerLoaded(
      selectedDate: selectedDate ?? this.selectedDate,
      blocks: blocks ?? this.blocks,
      windDownMinute: windDownMinute ?? this.windDownMinute,
      isSaving: isSaving ?? this.isSaving,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        selectedDate,
        blocks,
        windDownMinute,
        isSaving,
      ];
}
