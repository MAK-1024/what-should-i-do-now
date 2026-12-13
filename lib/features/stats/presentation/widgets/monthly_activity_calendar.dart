import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/focus/data/focus_session_store.dart';
import 'package:wsidappp/features/stats/domain/entities/streak_stats.dart';
import 'package:wsidappp/features/stats/domain/usecases/calculate_streak_and_stats_use_case.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';

/// Interactive monthly activity calendar with day-level completion details.
class MonthlyActivityCalendar extends StatefulWidget {
  const MonthlyActivityCalendar({
    super.key,
    required this.stats,
    this.initialDate,
  });

  final StreakStats stats;
  final DateTime? initialDate;

  @override
  State<MonthlyActivityCalendar> createState() =>
      _MonthlyActivityCalendarState();
}

class _MonthlyActivityCalendarState extends State<MonthlyActivityCalendar> {
  static const Color _flameOrange = Color(0xFFFF6B35);

  late DateTime _displayedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final DateTime now =
        CalculateStreakAndStatsUseCase.normalizeDay(widget.initialDate ?? DateTime.now());
    _displayedMonth = DateTime(now.year, now.month);
    _selectedDate = now;
  }

  void _changeMonth(int delta) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + delta,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final String localeName = Localizations.localeOf(context).toString();
    final DateTime today =
        CalculateStreakAndStatsUseCase.normalizeDay(DateTime.now());
    final String monthTitle =
        DateFormat.yMMMM(localeName).format(_displayedMonth);
    final int daysInMonth = DateUtils.getDaysInMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );
    final int firstWeekdayOffset =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday - 1;
    final int totalCells = firstWeekdayOffset + daysInMonth;
    final int rowCount = (totalCells / 7).ceil();

    final List<Task> dayTasks =
        widget.stats.completedTasksByDay[_selectedDate] ?? const <Task>[];
    final List<FocusSessionRecord> daySessions =
        widget.stats.focusSessionsByDay[_selectedDate] ??
            const <FocusSessionRecord>[];
    final String selectedFormatted =
        DateFormat.yMMMd(localeName).format(_selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BrandSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  IconButton(
                    key: const ValueKey<String>('calendar-prev-month'),
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      monthTitle,
                      textAlign: TextAlign.center,
                      style: context.typo.title2Bold.copyWith(
                        color: context.isLightTheme
                            ? brand.headlineText
                            : context.colors.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('calendar-next-month'),
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: l10n.shortWeekdays
                    .map(
                      (String label) => Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: context.typo.captionBold.copyWith(
                            color: brand.mutedText,
                          ),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
              const SizedBox(height: 8),
              for (int row = 0; row < rowCount; row++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: List<Widget>.generate(7, (int col) {
                      final int cellIndex = row * 7 + col;
                      final int dayNumber = cellIndex - firstWeekdayOffset + 1;
                      if (dayNumber < 1 || dayNumber > daysInMonth) {
                        return const Expanded(child: SizedBox(height: 38));
                      }
                      final DateTime day = DateTime(
                        _displayedMonth.year,
                        _displayedMonth.month,
                        dayNumber,
                      );
                      final bool isActive =
                          widget.stats.activeDates.contains(day);
                      final bool isToday = day == today;
                      final bool isSelected = day == _selectedDate;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDate = day),
                          child: Container(
                            height: 38,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive
                                  ? _flameOrange.withValues(
                                      alpha: isSelected ? 0.95 : 0.20,
                                    )
                                  : (isSelected
                                      ? brand.primaryAction
                                          .withValues(alpha: 0.16)
                                      : Colors.transparent),
                              border: isToday || isSelected
                                  ? Border.all(
                                      color: isSelected
                                          ? brand.primaryAction
                                          : _flameOrange,
                                      width: isSelected ? 2 : 1.4,
                                    )
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                '$dayNumber',
                                style: context.typo.captionBold.copyWith(
                                  color: isActive && isSelected
                                      ? Colors.white
                                      : (isActive
                                          ? _flameOrange
                                          : (context.isLightTheme
                                              ? brand.headlineText
                                              : context.colors.onSurface)),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BrandSurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.completedOnDate(selectedFormatted),
                style: context.typo.title2Bold.copyWith(
                  color: context.isLightTheme
                      ? brand.headlineText
                      : context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              if (dayTasks.isEmpty && daySessions.isEmpty)
                Text(
                  l10n.noActivityOnDay,
                  style: context.screenSubtitleStyle.copyWith(
                    color: brand.mutedText,
                  ),
                )
              else ...<Widget>[
                for (final Task t in dayTasks)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          size: 18,
                          color: brand.primaryAction,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.title,
                            style: context.typo.bodyBold.copyWith(
                              color: context.isLightTheme
                                  ? brand.headlineText
                                  : context.colors.onSurface,
                            ),
                          ),
                        ),
                        if (t.completedDurationSeconds != null)
                          Text(
                            l10n.formatCompletedDuration(
                              t.completedDurationSeconds!,
                            ),
                            style: context.metaTextStyle,
                          ),
                      ],
                    ),
                  ),
                for (final FocusSessionRecord s in daySessions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.dark_mode_rounded,
                          size: 18,
                          color: _flameOrange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.focusSessionLabel,
                            style: context.typo.bodyBold.copyWith(
                              color: context.isLightTheme
                                  ? brand.headlineText
                                  : context.colors.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          l10n.formatCompletedDuration(s.durationSeconds),
                          style: context.metaTextStyle,
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
