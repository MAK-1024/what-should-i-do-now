import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_state.dart';
import 'package:wsidappp/features/stats/presentation/widgets/monthly_activity_calendar.dart';
import 'package:wsidappp/features/stats/presentation/widgets/weekly_streak_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

/// Streak & Calendar screen opened from the AppBar flame pill (`/streak-calendar`).
class StreakCalendarPage extends StatelessWidget {
  const StreakCalendarPage({super.key, this.cubit});

  final StreakStatsCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider<StreakStatsCubit>.value(
        value: cubit!,
        child: const _StreakCalendarView(),
      );
    }
    try {
      final StreakStatsCubit existing = context.read<StreakStatsCubit>();
      existing.loadStats();
      return const _StreakCalendarView();
    } catch (_) {
      return BlocProvider<StreakStatsCubit>(
        create: (_) => getIt<StreakStatsCubit>()..loadStats(),
        child: const _StreakCalendarView(),
      );
    }
  }
}

class _StreakCalendarView extends StatelessWidget {
  const _StreakCalendarView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.streak),
      body: BlocBuilder<StreakStatsCubit, StreakStatsState>(
        builder: (BuildContext context, StreakStatsState state) {
          if (state is StreakStatsLoading || state is StreakStatsInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          final StreakStats stats = state is StreakStatsLoaded
              ? state.stats
              : StreakStats.empty;
          return RefreshIndicator(
            onRefresh: () => context.read<StreakStatsCubit>().loadStats(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: <Widget>[
                WeeklyStreakCard(
                  currentStreak: stats.currentStreak,
                  longestStreak: stats.longestStreak,
                  weekActiveDays: stats.currentWeekActiveDays,
                ),
                const SizedBox(height: 16),
                MonthlyActivityCalendar(stats: stats),
              ],
            ),
          );
        },
      ),
    );
  }
}
