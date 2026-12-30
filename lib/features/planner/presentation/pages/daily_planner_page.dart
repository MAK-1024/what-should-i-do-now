import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/planner/domain/entities/time_block.dart';
import 'package:wsidappp/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:wsidappp/features/planner/presentation/cubit/planner_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/shimmer/wsid_shimmer.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

class _PlannerDragPayload {
  const _PlannerDragPayload.unscheduled({
    required this.title,
    required this.blockType,
    required this.sourceId,
    required this.durationMinutes,
  }) : existingBlockId = null;

  const _PlannerDragPayload.existing({
    required String blockId,
    required this.title,
    required this.blockType,
    required this.durationMinutes,
  })  : existingBlockId = blockId,
        sourceId = null;

  final String? existingBlockId;
  final String title;
  final TimeBlockType blockType;
  final String? sourceId;
  final int durationMinutes;
}

/// Time-Blocking Daily Planner (جدول اليوم) with 06:00–24:00 vertical timeline,
/// drag-and-drop 30-min snapping, live current-time line, and wind-down cutoff.
class DailyPlannerPage extends StatelessWidget {
  const DailyPlannerPage({
    super.key,
    this.cubit,
    this.taskListCubit,
  });

  final PlannerCubit? cubit;
  final TaskListCubit? taskListCubit;

  @override
  Widget build(BuildContext context) {
    TaskListCubit? existingTasks;
    try {
      existingTasks = taskListCubit ?? context.read<TaskListCubit>();
    } catch (_) {
      existingTasks = null;
    }

    return MultiBlocProvider(
      providers: [
        if (cubit != null)
          BlocProvider<PlannerCubit>.value(value: cubit!)
        else
          BlocProvider<PlannerCubit>(
            create: (_) => getIt<PlannerCubit>()..loadDate(),
          ),
        if (existingTasks != null)
          BlocProvider<TaskListCubit>.value(value: existingTasks)
        else
          BlocProvider<TaskListCubit>(
            create: (_) => getIt<TaskListCubit>()..loadTasks(),
          ),
      ],
      child: const _DailyPlannerView(),
    );
  }
}

class _DailyPlannerView extends StatefulWidget {
  const _DailyPlannerView();

  @override
  State<_DailyPlannerView> createState() => _DailyPlannerViewState();
}

class _DailyPlannerViewState extends State<_DailyPlannerView> {
  static const double _hourHeight = 68.0;
  static const double _timeAxisWidth = 66.0;

  final GlobalKey _timelineKey = GlobalKey();
  late final ScrollController _scrollController;
  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  bool _unscheduledExpanded = true;
  int? _hoverSlotMinute;

  @override
  void initState() {
    super.initState();
    final int currentMin = (_now.hour * 60 + _now.minute)
        .clamp(TimeBlock.timelineStartMinute, TimeBlock.timelineEndMinute - 60);
    final double initialOffset =
        ((currentMin - TimeBlock.timelineStartMinute - 60).clamp(0, 1000)) /
            60.0 *
            _hourHeight;
    _scrollController = ScrollController(initialScrollOffset: initialOffset);
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  int _minuteFromGlobalOffset(Offset globalOffset) {
    final RenderBox? box =
        _timelineKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return TimeBlock.timelineStartMinute;
    final Offset local = box.globalToLocal(globalOffset);
    final int rawMinute = TimeBlock.timelineStartMinute +
        ((local.dy / _hourHeight) * 60).round();
    return TimeBlock.snapToHalfHour(rawMinute);
  }

  Future<void> _pickWindDownTime(BuildContext context, int currentMinute) async {
    final PlannerCubit cubit = context.read<PlannerCubit>();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (currentMinute ~/ 60) % 24,
        minute: currentMinute % 60,
      ),
    );
    if (picked != null) {
      int mins = picked.hour * 60 + picked.minute;
      if (mins < TimeBlock.timelineStartMinute + 60) {
        mins = TimeBlock.timelineEndMinute;
      }
      await cubit.setWindDownMinute(mins);
    }
  }

  Future<void> _openCreateBlockSheet(
    BuildContext context, {
    required int startMinute,
    TimeBlock? editing,
  }) async {
    final PlannerCubit cubit = context.read<PlannerCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TimeBlockEditorSheet(
        cubit: cubit,
        startMinute: startMinute,
        editing: editing,
      ),
    );
  }

  Future<void> _openBlockActions(
    BuildContext context,
    TimeBlock block,
  ) async {
    final l10n = context.l10n;
    final PlannerCubit cubit = context.read<PlannerCubit>();
    final ColorScheme colors = context.colors;

    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    '${block.title} • ${TimeBlock.formatMinuteOfDay(block.startMinute)}',
                    style: context.typo.title2Bold.copyWith(
                      color: colors.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                ListTile(
                  leading: Icon(
                    block.isCompleted
                        ? Icons.radio_button_unchecked_rounded
                        : Icons.check_circle_outline_rounded,
                    color: colors.primary,
                  ),
                  title: Text(
                    block.isCompleted ? l10n.pending : l10n.markDone,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    cubit.toggleComplete(block.id);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.timer_outlined, color: colors.primary),
                  title: Text(l10n.plannerStartFocus),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    context.go(RouteList.focus);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.edit_outlined, color: colors.onSurface),
                  title: Text(l10n.edit),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _openCreateBlockSheet(
                      context,
                      startMinute: block.startMinute,
                      editing: block,
                    );
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.event_busy_outlined,
                    color: colors.error,
                  ),
                  title: Text(
                    l10n.plannerReturnUnscheduled,
                    style: TextStyle(color: colors.error),
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    cubit.removeBlock(block.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _typeAccent(TimeBlockType type, ColorScheme colors) {
    return switch (type) {
      TimeBlockType.task => colors.primary,
      TimeBlockType.habit => const Color(0xFFD97706),
      TimeBlockType.focus => const Color(0xFF2A9D8F),
    };
  }

  IconData _typeIcon(TimeBlockType type) {
    return switch (type) {
      TimeBlockType.task => Icons.check_box_outlined,
      TimeBlockType.habit => Icons.repeat_rounded,
      TimeBlockType.focus => Icons.bolt_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme colors = context.colors;
    final brand = context.brand;
    final DateTime today = TimeBlock.normalizeDay(DateTime.now());

    return Scaffold(
      backgroundColor: brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.dailyPlanner),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: BlocBuilder<PlannerCubit, PlannerState>(
              builder: (BuildContext context, PlannerState state) {
                return switch (state) {
                  PlannerInitial() || PlannerLoading() =>
                    const WsidShimmerPageLoader(),
                  PlannerLoaded(
                    :final DateTime selectedDate,
                    :final List<TimeBlock> blocks,
                    :final int windDownMinute,
                  ) =>
                    Column(
                      children: <Widget>[
                        // Date Switcher + Wind-Down Cutoff Header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                          child: Row(
                            children: <Widget>[
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    context.read<PlannerCubit>().selectDate(
                                          selectedDate.subtract(
                                            const Duration(days: 1),
                                          ),
                                        ),
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () async {
                                  final DateTime? picked = await showDatePicker(
                                    context: context,
                                    initialDate: selectedDate,
                                    firstDate: DateTime(2024),
                                    lastDate: DateTime(2030),
                                  );
                                  if (picked != null && context.mounted) {
                                    await context
                                        .read<PlannerCubit>()
                                        .selectDate(picked);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer
                                        .withValues(alpha: 0.55),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    selectedDate == today
                                        ? '${l10n.plannerToday} • ${DateFormat.MMMd('en').format(selectedDate)}'
                                        : DateFormat.yMMMd('en')
                                            .format(selectedDate),
                                    style: context.typo.captionBold.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    context.read<PlannerCubit>().selectDate(
                                          selectedDate.add(
                                            const Duration(days: 1),
                                          ),
                                        ),
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                              const Spacer(),
                              InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () =>
                                    _pickWindDownTime(context, windDownMinute),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.surfaceContainerHighest
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: colors.outlineVariant,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        Icons.bedtime_outlined,
                                        size: 14,
                                        color: colors.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        TimeBlock.formatMinuteOfDay(
                                          windDownMinute,
                                        ),
                                        style:
                                            context.typo.captionBold.copyWith(
                                          fontSize: 11,
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Collapsible Unscheduled Tray
                        _UnscheduledTray(
                          expanded: _unscheduledExpanded,
                          scheduledSourceIds: blocks
                              .map((TimeBlock b) => b.sourceId)
                              .whereType<String>()
                              .toSet(),
                          onToggleExpand: () => setState(
                            () => _unscheduledExpanded = !_unscheduledExpanded,
                          ),
                          onQuickTap: (Task task) {
                            final int nextMin = TimeBlock.snapToHalfHour(
                              _now.hour * 60 + _now.minute + 30,
                            );
                            HapticFeedback.selectionClick();
                            context.read<PlannerCubit>().addBlock(
                                  title: task.title,
                                  blockType:
                                      task.repeatInterval != RepeatInterval.none
                                          ? TimeBlockType.habit
                                          : TimeBlockType.task,
                                  sourceId: task.id,
                                  startMinute: nextMin,
                                  durationMinutes:
                                      task.estimatedDuration ?? 30,
                                );
                          },
                        ),

                        // Scrollable 06:00 - 24:00 Vertical Timeline
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
                            child: DragTarget<_PlannerDragPayload>(
                              onMove: (DragTargetDetails<_PlannerDragPayload>
                                  details) {
                                final int snapped =
                                    _minuteFromGlobalOffset(details.offset);
                                if (_hoverSlotMinute != snapped) {
                                  setState(() => _hoverSlotMinute = snapped);
                                }
                              },
                              onLeave: (_) =>
                                  setState(() => _hoverSlotMinute = null),
                              onAcceptWithDetails:
                                  (DragTargetDetails<_PlannerDragPayload>
                                      details) {
                                final int snapped =
                                    _minuteFromGlobalOffset(details.offset);
                                setState(() => _hoverSlotMinute = null);
                                HapticFeedback.selectionClick();
                                final _PlannerDragPayload data = details.data;
                                if (data.existingBlockId != null) {
                                  context
                                      .read<PlannerCubit>()
                                      .moveBlock(data.existingBlockId!, snapped);
                                } else {
                                  context.read<PlannerCubit>().addBlock(
                                        title: data.title,
                                        blockType: data.blockType,
                                        sourceId: data.sourceId,
                                        startMinute: snapped,
                                        durationMinutes: data.durationMinutes,
                                      );
                                }
                              },
                              builder: (
                                BuildContext context,
                                List<_PlannerDragPayload?> candidateData,
                                List<dynamic> rejectedData,
                              ) {
                                const double totalHeight =
                                    18 * _hourHeight; // 06:00 to 24:00
                                final double windDownTop =
                                    ((windDownMinute -
                                                TimeBlock.timelineStartMinute) /
                                            60.0) *
                                        _hourHeight;
                                final bool isToday = selectedDate == today;
                                final int nowMin =
                                    _now.hour * 60 + _now.minute;
                                final bool showNowLine = isToday &&
                                    nowMin >= TimeBlock.timelineStartMinute &&
                                    nowMin <= TimeBlock.timelineEndMinute;
                                final double nowTop =
                                    ((nowMin - TimeBlock.timelineStartMinute) /
                                            60.0) *
                                        _hourHeight;

                                return SizedBox(
                                  key: _timelineKey,
                                  height: totalHeight,
                                  child: Stack(
                                    children: <Widget>[
                                      // Wind-down dimmed area below cutoff
                                      if (windDownTop < totalHeight)
                                        Positioned(
                                          top: windDownTop.clamp(0, totalHeight),
                                          left: 0,
                                          right: 0,
                                          bottom: 0,
                                          child: IgnorePointer(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: colors
                                                    .surfaceContainerHighest
                                                    .withValues(alpha: 0.35),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                            ),
                                          ),
                                        ),

                                      // Hourly & half-hour grid + tap-to-create
                                      for (int h = 6; h < 24; h++)
                                        Positioned(
                                          top: (h - 6) * _hourHeight,
                                          left: 0,
                                          right: 0,
                                          height: _hourHeight,
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              SizedBox(
                                                width: _timeAxisWidth,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsetsDirectional
                                                          .only(end: 8),
                                                  child: Text(
                                                    TimeBlock.formatMinuteOfDay(
                                                      h * 60,
                                                    ),
                                                    textAlign: TextAlign.end,
                                                    style: context.typo.caption
                                                        .copyWith(
                                                      fontSize: 10.5,
                                                      color: colors
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                  children: <Widget>[
                                                    Expanded(
                                                      child: InkWell(
                                                        onTap: () =>
                                                            _openCreateBlockSheet(
                                                          context,
                                                          startMinute: h * 60,
                                                        ),
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            border: Border(
                                                              top: BorderSide(
                                                                color: colors
                                                                    .outlineVariant
                                                                    .withValues(
                                                                  alpha: 0.65,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: InkWell(
                                                        onTap: () =>
                                                            _openCreateBlockSheet(
                                                          context,
                                                          startMinute:
                                                              h * 60 + 30,
                                                        ),
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            border: Border(
                                                              top: BorderSide(
                                                                color: colors
                                                                    .outlineVariant
                                                                    .withValues(
                                                                  alpha: 0.28,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                      // Drag hover preview indicator
                                      if (_hoverSlotMinute != null)
                                        PositionedDirectional(
                                          top: ((_hoverSlotMinute! -
                                                      TimeBlock
                                                          .timelineStartMinute) /
                                                  60.0) *
                                              _hourHeight,
                                          start: _timeAxisWidth,
                                          end: 4,
                                          height: _hourHeight / 2,
                                          child: IgnorePointer(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: colors.primary
                                                    .withValues(alpha: 0.16),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: colors.primary,
                                                  width: 1.5,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                      // Scheduled TimeBlock cards
                                      for (final TimeBlock block in blocks)
                                        PositionedDirectional(
                                          top: ((block.startMinute -
                                                      TimeBlock
                                                          .timelineStartMinute) /
                                                  60.0) *
                                              _hourHeight,
                                          start: _timeAxisWidth + 2,
                                          end: 4,
                                          height: ((block.durationMinutes /
                                                      60.0) *
                                                  _hourHeight)
                                              .clamp(32.0, totalHeight),
                                          child: LongPressDraggable<
                                              _PlannerDragPayload>(
                                            data: _PlannerDragPayload.existing(
                                              blockId: block.id,
                                              title: block.title,
                                              blockType: block.blockType,
                                              durationMinutes:
                                                  block.durationMinutes,
                                            ),
                                            onDragStarted: () => HapticFeedback
                                                .selectionClick(),
                                            feedback: Material(
                                              color: Colors.transparent,
                                              child: SizedBox(
                                                width: 240,
                                                child: _TimeBlockCard(
                                                  block: block,
                                                  accent: _typeAccent(
                                                    block.blockType,
                                                    colors,
                                                  ),
                                                  icon: _typeIcon(
                                                    block.blockType,
                                                  ),
                                                  onTap: () {},
                                                ),
                                              ),
                                            ),
                                            childWhenDragging: Opacity(
                                              opacity: 0.35,
                                              child: _TimeBlockCard(
                                                block: block,
                                                accent: _typeAccent(
                                                  block.blockType,
                                                  colors,
                                                ),
                                                icon:
                                                    _typeIcon(block.blockType),
                                                onTap: () {},
                                              ),
                                            ),
                                            child: _TimeBlockCard(
                                              block: block,
                                              accent: _typeAccent(
                                                block.blockType,
                                                colors,
                                              ),
                                              icon: _typeIcon(block.blockType),
                                              onTap: () => _openBlockActions(
                                                context,
                                                block,
                                              ),
                                            ),
                                          ),
                                        ),

                                      // Wind-Down Cutoff Line
                                      if (windDownTop >= 0 &&
                                          windDownTop <= totalHeight)
                                        PositionedDirectional(
                                          top: windDownTop,
                                          start: _timeAxisWidth - 4,
                                          end: 0,
                                          child: IgnorePointer(
                                            child: Row(
                                              children: <Widget>[
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: colors.surface,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                    border: Border.all(
                                                      color: colors.outline,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    l10n.plannerWindDown,
                                                    style: context.typo.caption
                                                        .copyWith(
                                                      fontSize: 10,
                                                      color: colors
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Divider(
                                                    color: colors.outline,
                                                    thickness: 1.2,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      // Live Current Time Indicator
                                      if (showNowLine)
                                        PositionedDirectional(
                                          top: nowTop - 4,
                                          start: _timeAxisWidth - 5,
                                          end: 0,
                                          child: IgnorePointer(
                                            child: Row(
                                              children: <Widget>[
                                                Container(
                                                  width: 9,
                                                  height: 9,
                                                  decoration: BoxDecoration(
                                                    color: colors.error,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Container(
                                                    height: 1.8,
                                                    color: colors.error,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _UnscheduledTray extends StatelessWidget {
  const _UnscheduledTray({
    required this.expanded,
    required this.scheduledSourceIds,
    required this.onToggleExpand,
    required this.onQuickTap,
  });

  final bool expanded;
  final Set<String> scheduledSourceIds;
  final VoidCallback onToggleExpand;
  final ValueChanged<Task> onQuickTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme colors = context.colors;

    return BlocBuilder<TaskListCubit, TaskListState>(
      builder: (BuildContext context, TaskListState taskState) {
        final List<Task> tasks = taskState.mapOrNull(
              loaded: (l) => l.tasks
                  .where(
                    (Task t) =>
                        t.status != TaskStatus.completed &&
                        !scheduledSourceIds.contains(t.id),
                  )
                  .toList(growable: false),
            ) ??
            const <Task>[];

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              InkWell(
                onTap: onToggleExpand,
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.inbox_outlined,
                      size: 16,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${l10n.plannerUnscheduled} (${tasks.length})',
                      style: context.typo.captionBold.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              if (expanded) ...<Widget>[
                const SizedBox(height: 6),
                if (tasks.isEmpty)
                  Text(
                    l10n.plannerDragHint,
                    style: context.typo.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        for (final Task task in tasks) ...<Widget>[
                          LongPressDraggable<_PlannerDragPayload>(
                            data: _PlannerDragPayload.unscheduled(
                              title: task.title,
                              blockType:
                                  task.repeatInterval != RepeatInterval.none
                                      ? TimeBlockType.habit
                                      : TimeBlockType.task,
                              sourceId: task.id,
                              durationMinutes: task.estimatedDuration ?? 30,
                            ),
                            onDragStarted: () =>
                                HapticFeedback.selectionClick(),
                            feedback: Material(
                              color: Colors.transparent,
                              child: Chip(
                                backgroundColor: colors.primaryContainer,
                                label: Text(task.title),
                              ),
                            ),
                            child: ActionChip(
                              avatar: Icon(
                                task.repeatInterval != RepeatInterval.none
                                    ? Icons.repeat_rounded
                                    : Icons.drag_indicator_rounded,
                                size: 15,
                                color: colors.primary,
                              ),
                              label: Text(
                                task.title,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onPressed: () => onQuickTap(task),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TimeBlockCard extends StatelessWidget {
  const _TimeBlockCard({
    required this.block,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  final TimeBlock block;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: block.isCompleted
              ? colors.surfaceContainerHighest.withValues(alpha: 0.7)
              : accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accent.withValues(alpha: 0.45)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Row(
            children: <Widget>[
              Container(width: 4, color: accent),
              const SizedBox(width: 8),
              Icon(
                block.isCompleted ? Icons.check_circle_rounded : icon,
                size: 15,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  block.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.captionBold.copyWith(
                    color: colors.onSurface,
                    decoration:
                        block.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: Text(
                  '${block.durationMinutes}m',
                  style: context.typo.caption.copyWith(
                    fontSize: 10.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeBlockEditorSheet extends StatefulWidget {
  const _TimeBlockEditorSheet({
    required this.cubit,
    required this.startMinute,
    this.editing,
  });

  final PlannerCubit cubit;
  final int startMinute;
  final TimeBlock? editing;

  @override
  State<_TimeBlockEditorSheet> createState() => _TimeBlockEditorSheetState();
}

class _TimeBlockEditorSheetState extends State<_TimeBlockEditorSheet> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.editing?.title ?? '',
  );
  late TimeBlockType _type = widget.editing?.blockType ?? TimeBlockType.task;
  late int _duration = widget.editing?.durationMinutes ?? 30;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String title = _titleController.text.trim();
    if (title.isEmpty) return;

    if (widget.editing != null) {
      await widget.cubit.updateBlock(
        widget.editing!.id,
        title: title,
        durationMinutes: _duration,
      );
    } else {
      await widget.cubit.addBlock(
        title: title,
        blockType: _type,
        startMinute: widget.startMinute,
        durationMinutes: _duration,
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme colors = context.colors;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              '${l10n.plannerNewBlock} • ${TimeBlock.formatMinuteOfDay(widget.startMinute)}',
              style: context.typo.h3Bold.copyWith(color: colors.onSurface),
            ),
            const SizedBox(height: 14),
            WsidTextField(
              controller: _titleController,
              label: l10n.taskTitleLabel,
              hintText: l10n.plannerBlockTitleHint,
              prefixIcon: Icons.edit_note_rounded,
              isRequired: true,
            ),
            const SizedBox(height: 12),
            if (widget.editing == null) ...<Widget>[
              SegmentedButton<TimeBlockType>(
                showSelectedIcon: false,
                segments: <ButtonSegment<TimeBlockType>>[
                  ButtonSegment<TimeBlockType>(
                    value: TimeBlockType.task,
                    label: Text(l10n.plannerTypeTask),
                  ),
                  ButtonSegment<TimeBlockType>(
                    value: TimeBlockType.habit,
                    label: Text(l10n.plannerTypeHabit),
                  ),
                  ButtonSegment<TimeBlockType>(
                    value: TimeBlockType.focus,
                    label: Text(l10n.plannerTypeFocus),
                  ),
                ],
                selected: <TimeBlockType>{_type},
                onSelectionChanged: (Set<TimeBlockType> sel) =>
                    setState(() => _type = sel.first),
              ),
              const SizedBox(height: 12),
            ],
            Wrap(
              spacing: 8,
              children: <int>[15, 30, 45, 60, 90]
                  .map(
                    (int mins) => ChoiceChip(
                      label: Text('${mins}m'),
                      selected: _duration == mins,
                      onSelected: (_) => setState(() => _duration = mins),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: 18),
            WsidButton(
              label: l10n.save,
              isExpanded: true,
              size: WsidButtonSize.large,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
