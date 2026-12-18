import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/features/focus/data/focus_session_store.dart';
import 'package:wsidappp/features/focus/presentation/cubit/focus_state.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';

/// Manages the standalone Focus tab countdown timer.
class FocusCubit extends Cubit<FocusState> {
  FocusCubit({
    this.tickDuration = const Duration(seconds: 1),
    Future<void> Function()? onAlarm,
    FocusSessionStore? sessionStore,
  })  : _onAlarm = onAlarm ?? _defaultAlarm,
        _sessionStore = sessionStore ?? _resolveStore(),
        super(const FocusState());

  final Duration tickDuration;
  final Future<void> Function() _onAlarm;
  final FocusSessionStore? _sessionStore;
  Timer? _timer;

  static FocusSessionStore? _resolveStore() {
    try {
      return getIt.isRegistered<FocusSessionStore>()
          ? getIt<FocusSessionStore>()
          : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _defaultAlarm() async {
    await HapticFeedback.heavyImpact();
    await SystemSound.play(SystemSoundType.alert);
  }

  void setDuration(int seconds) {
    if (state.isRunning) return;
    final int clamped = seconds.clamp(0, 23 * 3600 + 59 * 60 + 59);
    emit(
      state.copyWith(
        selectedSeconds: clamped,
        totalSeconds: clamped,
        remainingSeconds: clamped,
        isCompleted: false,
      ),
    );
  }

  void start() {
    if (state.selectedSeconds <= 0) return;
    _timer?.cancel();
    emit(
      state.copyWith(
        totalSeconds: state.selectedSeconds,
        remainingSeconds: state.selectedSeconds,
        isRunning: true,
        isPaused: false,
        isCompleted: false,
      ),
    );
    _timer = Timer.periodic(tickDuration, (_) => _onTick());
  }

  void _onTick() {
    if (isClosed || !state.isRunning || state.isPaused) return;
    if (state.remainingSeconds <= 1) {
      _timer?.cancel();
      emit(
        state.copyWith(
          remainingSeconds: 0,
          isPaused: true,
          isCompleted: true,
        ),
      );
      unawaited(_recordSessionAndRefreshStreak());
      unawaited(_onAlarm());
      return;
    }
    emit(state.copyWith(remainingSeconds: state.remainingSeconds - 1));
  }

  Future<void> _recordSessionAndRefreshStreak() async {
    final DateTime completedAt = DateTime.now();
    if (getIt.isRegistered<StreakStatsCubit>()) {
      getIt<StreakStatsCubit>().recordCompletionOptimistically(
        completedAt: completedAt,
      );
    }
    if (_sessionStore != null) {
      await _sessionStore.recordSession(
        completedAt: completedAt,
        durationSeconds: state.totalSeconds,
      );
    }
    if (getIt.isRegistered<StreakStatsCubit>()) {
      await getIt<StreakStatsCubit>().loadStats();
    }
  }

  void togglePause() {
    if (!state.isRunning) return;
    emit(state.copyWith(isPaused: !state.isPaused));
  }

  void stop() {
    _timer?.cancel();
    emit(
      state.copyWith(
        remainingSeconds: state.selectedSeconds,
        totalSeconds: state.selectedSeconds,
        isRunning: false,
        isPaused: false,
        isCompleted: false,
      ),
    );
  }

  void dismissCompletion() {
    stop();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
