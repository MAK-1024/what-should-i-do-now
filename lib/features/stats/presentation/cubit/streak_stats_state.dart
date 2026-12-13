import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';

sealed class StreakStatsState extends Equatable {
  const StreakStatsState();

  @override
  List<Object?> get props => const <Object?>[];
}

final class StreakStatsInitial extends StreakStatsState {
  const StreakStatsInitial();
}

final class StreakStatsLoading extends StreakStatsState {
  const StreakStatsLoading();
}

final class StreakStatsLoaded extends StreakStatsState {
  const StreakStatsLoaded(this.stats);

  final StreakStats stats;

  @override
  List<Object?> get props => <Object?>[stats];
}

final class StreakStatsError extends StreakStatsState {
  const StreakStatsError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
