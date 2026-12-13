import 'package:freezed_annotation/freezed_annotation.dart';

part 'focus_state.freezed.dart';

/// Immutable state for the standalone [FocusCubit] timer.
@freezed
abstract class FocusState with _$FocusState {
  const factory FocusState({
    @Default(1800) int selectedSeconds,
    @Default(1800) int totalSeconds,
    @Default(1800) int remainingSeconds,
    @Default(false) bool isRunning,
    @Default(false) bool isPaused,
    @Default(false) bool isCompleted,
  }) = _FocusState;
}
