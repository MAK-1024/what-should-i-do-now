import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_state.dart';
import 'package:wsidappp/features/stats/presentation/widgets/monthly_activity_calendar.dart';
import 'package:wsidappp/features/stats/presentation/widgets/weekly_streak_card.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

/// Full Streak & Statistics screen opened from Profile (`/streak-stats`).
class StreakStatsPage extends StatelessWidget {
  const StreakStatsPage({super.key, this.cubit});

  final StreakStatsCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider<StreakStatsCubit>.value(
        value: cubit!,
        child: const _StreakStatsView(),
      );
    }
    try {
      final StreakStatsCubit existing = context.read<StreakStatsCubit>();
      existing.loadStats();
      return const _StreakStatsView();
    } catch (_) {
      return BlocProvider<StreakStatsCubit>(
        create: (_) => getIt<StreakStatsCubit>()..loadStats(),
        child: const _StreakStatsView(),
      );
    }
  }
}

class _StreakStatsView extends StatelessWidget {
  const _StreakStatsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return Scaffold(
      backgroundColor: brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.streakAndStats),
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
                const SizedBox(height: 12),
                BrandSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.emoji_events_rounded,
                        color: brand.primaryAction,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        l10n.longestStreak,
                        style: context.typo.bodyBold.copyWith(
                          color: context.isLightTheme
                              ? brand.headlineText
                              : context.colors.onSurface,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l10n.daysStreak(stats.longestStreak),
                        style: context.typo.title2Bold.copyWith(
                          color: brand.primaryAction,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                MonthlyActivityCalendar(stats: stats),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _WeeklyComparisonCard(
                        title: l10n.tasksCompleted,
                        thisWeekValue: '${stats.tasksCompletedThisWeek}',
                        lastWeekValue: '${stats.tasksCompletedLastWeek}',
                        icon: Icons.check_circle_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _WeeklyComparisonCard(
                        title: l10n.totalFocusTime,
                        thisWeekValue:
                            l10n.minutesLong(stats.focusMinutesThisWeek),
                        lastWeekValue:
                            l10n.minutesLong(stats.focusMinutesLastWeek),
                        icon: Icons.timer_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _MostProductiveCategoryCard(stats: stats),
                const SizedBox(height: 16),
                _EstimatedVsActualCard(stats: stats),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeeklyComparisonCard extends StatelessWidget {
  const _WeeklyComparisonCard({
    required this.title,
    required this.thisWeekValue,
    required this.lastWeekValue,
    required this.icon,
  });

  final String title;
  final String thisWeekValue;
  final String lastWeekValue;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    return BrandSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: brand.primaryAction, size: 22),
          const SizedBox(height: 10),
          Text(
            title,
            style: context.typo.captionBold.copyWith(color: brand.mutedText),
          ),
          const SizedBox(height: 6),
          Text(
            '$thisWeekValue ${l10n.thisWeek}',
            style: context.typo.title2Bold.copyWith(
              color: context.isLightTheme
                  ? brand.headlineText
                  : context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$lastWeekValue ${l10n.lastWeek}',
            style: context.metaTextStyle,
          ),
        ],
      ),
    );
  }
}

class _MostProductiveCategoryCard extends StatelessWidget {
  const _MostProductiveCategoryCard({required this.stats});

  final StreakStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final Category? cat = stats.mostProductiveCategory;

    return BrandSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.mostProductiveCategory,
            style: context.typo.captionBold.copyWith(color: brand.mutedText),
          ),
          const SizedBox(height: 10),
          if (cat == null)
            Text(
              l10n.noCategoryDataYet,
              style: context.screenSubtitleStyle.copyWith(
                color: brand.mutedText,
              ),
            )
          else
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: CategoryAppearance.colorForHex(cat.color)
                        .iconCircleColor
                        .withValues(alpha: 0.16),
                    borderRadius: context.radius.md,
                  ),
                  child: Icon(
                    CategoryAppearance.iconForKey(cat.icon).icon,
                    color: CategoryAppearance.colorForHex(cat.color)
                        .iconCircleColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    cat.name,
                    style: context.typo.title2Bold.copyWith(
                      color: context.isLightTheme
                          ? brand.headlineText
                          : context.colors.onSurface,
                    ),
                  ),
                ),
                Text(
                  l10n.taskCount(stats.mostProductiveCategoryCount),
                  style: context.typo.bodyBold.copyWith(
                    color: brand.primaryAction,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EstimatedVsActualCard extends StatelessWidget {
  const _EstimatedVsActualCard({required this.stats});

  final StreakStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final double? est = stats.averageEstimatedMinutes;
    final double? act = stats.averageActualMinutes;

    return BrandSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.estimatedVsActual,
            style: context.typo.captionBold.copyWith(color: brand.mutedText),
          ),
          const SizedBox(height: 10),
          if (est == null || act == null)
            Text(
              l10n.noTimedTasksYet,
              style: context.screenSubtitleStyle.copyWith(
                color: brand.mutedText,
              ),
            )
          else
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.estimatedAvgLabel,
                        style: context.metaTextStyle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.minutesLong(est.round()),
                        style: context.typo.title2Bold.copyWith(
                          color: context.isLightTheme
                              ? brand.headlineText
                              : context.colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.actualAvgLabel,
                        style: context.metaTextStyle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.minutesLong(act.round()),
                        style: context.typo.title2Bold.copyWith(
                          color: brand.primaryAction,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
