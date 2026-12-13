import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';

/// Weekly Mo–Su streak card with connected active day badges and milestone shields.
class WeeklyStreakCard extends StatelessWidget {
  const WeeklyStreakCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.weekActiveDays,
    this.todayWeekdayIndex,
  });

  final int currentStreak;
  final int longestStreak;
  final List<bool> weekActiveDays;
  final int? todayWeekdayIndex;

  static const Color _flameOrange = Color(0xFFFF6B35);
  static const List<int> _milestones = <int>[3, 7, 14, 30];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final int todayIdx = todayWeekdayIndex ?? (DateTime.now().weekday - 1);
    final List<String> labels = l10n.shortWeekdays;

    return BrandSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: List<Widget>.generate(7, (int i) {
              final bool isToday = i == todayIdx;
              return Expanded(
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: context.typo.captionBold.copyWith(
                    color: isToday
                        ? (context.isLightTheme
                            ? brand.primaryAction
                            : Colors.white)
                        : brand.mutedText,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            children: List<Widget>.generate(7, (int i) {
              final bool active =
                  i < weekActiveDays.length && weekActiveDays[i];
              final bool prevActive =
                  i > 0 && i - 1 < weekActiveDays.length && weekActiveDays[i - 1];
              final bool nextActive = i + 1 < weekActiveDays.length &&
                  weekActiveDays[i + 1];
              final bool isToday = i == todayIdx;

              return Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(
                    color: active
                        ? _flameOrange.withValues(
                            alpha: context.isLightTheme ? 0.14 : 0.22,
                          )
                        : Colors.transparent,
                    borderRadius: BorderRadiusDirectional.horizontal(
                      start: prevActive
                          ? Radius.zero
                          : const Radius.circular(20),
                      end: nextActive
                          ? Radius.zero
                          : const Radius.circular(20),
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active
                            ? _flameOrange
                            : (isToday
                                ? brand.primaryAction.withValues(alpha: 0.12)
                                : Colors.transparent),
                        border: active
                            ? null
                            : Border.all(
                                color: isToday
                                    ? brand.primaryAction
                                    : context.colors.outlineVariant,
                                width: isToday ? 1.8 : 1.2,
                              ),
                      ),
                      child: active
                          ? const Icon(
                              Icons.local_fire_department_rounded,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              const Icon(
                Icons.local_fire_department_rounded,
                color: _flameOrange,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.daysStreak(currentStreak),
                style: context.typo.title2Bold.copyWith(
                  color: context.isLightTheme
                      ? brand.headlineText
                      : context.colors.onSurface,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: _milestones.map((int m) {
                  final bool unlocked =
                      longestStreak >= m || currentStreak >= m;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: unlocked
                            ? brand.primaryAction.withValues(alpha: 0.14)
                            : context.colors.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                        borderRadius: context.radius.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.shield_rounded,
                            size: 13,
                            color: unlocked
                                ? brand.primaryAction
                                : brand.mutedText,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '$m',
                            style: context.typo.captionBold.copyWith(
                              fontSize: 11,
                              color: unlocked
                                  ? brand.primaryAction
                                  : brand.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
