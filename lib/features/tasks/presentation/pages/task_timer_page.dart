import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/timer/timer_countdown_ring.dart';
import 'package:wsidappp/shared/widgets/timer/timer_wheel_picker.dart';
import 'package:wsidappp/shared/widgets/wsid_celebration_overlay.dart';
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';

/// Two-stage task timer screen:
/// 1. **Set Timer**: Pre-populated from [Task.estimatedDuration] (or 30 mins).
/// 2. **Timer Started**: Circular countdown ring with Pause/Resume, Stop,
///    Task Done (persists exact elapsed seconds), and Exit Task.
class TaskTimerPage extends StatefulWidget {
  const TaskTimerPage({
    super.key,
    required this.task,
    this.tickDuration = const Duration(seconds: 1),
  });

  final Task task;
  final Duration tickDuration;

  @override
  State<TaskTimerPage> createState() => _TaskTimerPageState();
}

class _TaskTimerPageState extends State<TaskTimerPage> {
  static const int _defaultMinutes = 30;

  late int _selectedSeconds;
  late int _initialSeconds;
  late int _remainingSeconds;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _isCompleted = false;
  bool _isSubmitting = false;
  Timer? _timer;
  late final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    final int? est = widget.task.estimatedDuration;
    _selectedSeconds = (est != null && est > 0 ? est : _defaultMinutes) * 60;
    _initialSeconds = _selectedSeconds;
    _remainingSeconds = _selectedSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _confettiController.dispose();
    super.dispose();
  }

  void _startCountdown() {
    if (_selectedSeconds <= 0) return;
    HapticFeedback.mediumImpact();
    _timer?.cancel();
    setState(() {
      _initialSeconds = _selectedSeconds;
      _remainingSeconds = _selectedSeconds;
      _isRunning = true;
      _isPaused = false;
      _isCompleted = false;
    });
    _startTicker();

    final TaskListCubit? taskListCubit = _tryReadTaskListCubit();
    if (taskListCubit != null) {
      final Task current =
          taskListCubit.state.taskById(widget.task.id) ?? widget.task;
      if (current.status == TaskStatus.pending ||
          current.status == TaskStatus.archived) {
        unawaited(taskListCubit.changeTaskStatus(current, TaskStatus.inProgress));
      }
    }
    if (getIt.isRegistered<NotificationService>()) {
      final int minutes = (_selectedSeconds / 60).ceil().clamp(1, 1440);
      unawaited(
        getIt<NotificationService>().scheduleTaskTimer(
          widget.task.copyWith(estimatedDuration: minutes),
        ),
      );
    }
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(widget.tickDuration, (_) {
      if (!mounted || _isPaused) return;
      if (_remainingSeconds <= 1) {
        _timer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isPaused = true;
          _isCompleted = true;
        });
        unawaited(_onTimerFinished());
        return;
      }
      setState(() {
        _remainingSeconds -= 1;
      });
    });
  }

  Future<void> _onTimerFinished() async {
    _confettiController.play();
    await HapticFeedback.heavyImpact();
    await SystemSound.play(SystemSoundType.alert);
  }

  void _togglePause() {
    HapticFeedback.lightImpact();
    setState(() {
      _isPaused = !_isPaused;
    });
    if (getIt.isRegistered<NotificationService>()) {
      final NotificationService notif = getIt<NotificationService>();
      if (_isPaused) {
        unawaited(notif.cancelTaskTimer());
      } else if (_remainingSeconds > 0) {
        final int minutes = (_remainingSeconds / 60).ceil().clamp(1, 1440);
        unawaited(
          notif.scheduleTaskTimer(
            widget.task.copyWith(estimatedDuration: minutes),
          ),
        );
      }
    }
  }

  Future<void> _stopTimer() async {
    unawaited(HapticFeedback.lightImpact());
    final l10n = context.l10n;
    final bool confirmed = await WsidConfirmationDialog.show(
      context,
      title: l10n.stopTimerConfirmTitle,
      message: l10n.stopTimerConfirmMessage,
      confirmLabel: l10n.stopTimerConfirmAction,
      cancelLabel: l10n.keepTimerAction,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    _timer?.cancel();
    if (getIt.isRegistered<NotificationService>()) {
      unawaited(getIt<NotificationService>().cancelTaskTimer());
    }
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _isCompleted = false;
      _remainingSeconds = _selectedSeconds;
    });
  }

  Future<void> _completeTask({required bool fromRunningTimer}) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    _timer?.cancel();

    final TaskListCubit? cubit = _tryReadTaskListCubit();
    if (cubit != null) {
      final Task current = cubit.state.taskById(widget.task.id) ?? widget.task;
      final int? elapsedSeconds = fromRunningTimer
          ? (_initialSeconds - _remainingSeconds).clamp(1, _initialSeconds)
          : null;

      if (current.status == TaskStatus.pending ||
          current.status == TaskStatus.archived) {
        final bool started = await cubit.changeTaskStatus(
          current,
          TaskStatus.inProgress,
        );
        if (!started || !mounted) {
          if (mounted) setState(() => _isSubmitting = false);
          return;
        }
      }

      final Task latest = cubit.state.taskById(widget.task.id) ?? current;
      await cubit.changeTaskStatus(
        latest,
        TaskStatus.completed,
        completedDurationSeconds: elapsedSeconds,
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  TaskListCubit? _tryReadTaskListCubit() {
    try {
      return context.read<TaskListCubit>();
    } catch (_) {
      return null;
    }
  }

  Category? _findCategory(BuildContext context, String? categoryId) {
    if (categoryId == null) return null;
    try {
      return context.watch<CategoryCubit>().state.maybeWhen(
            loaded: (List<Category> categories, _) {
              for (final Category c in categories) {
                if (c.id == categoryId) return c;
              }
              return null;
            },
            orElse: () => null,
          );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final Category? category = _findCategory(context, widget.task.categoryId);
    final Color categoryColor =
        CategoryAppearance.colorForHex(category?.color).iconCircleColor;
    final IconData categoryIcon =
        CategoryAppearance.iconForKey(category?.icon).icon;

    return Scaffold(
      backgroundColor: brand.pageBackground,
      appBar: WsidAppBar.sub(
        title: _isRunning ? l10n.timer : l10n.setTimer,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    key: const ValueKey<String>('task-timer-primary-btn'),
                    onPressed: _isSubmitting
                        ? null
                        : (_isRunning
                            ? () => _completeTask(fromRunningTimer: true)
                            : (_selectedSeconds > 0 ? _startCountdown : null)),
                    style: FilledButton.styleFrom(
                      backgroundColor: context.isLightTheme
                          ? brand.primaryAction
                          : const Color(0xFF5D8775),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: context.radius.lg,
                      ),
                      textStyle: context.typo.title1Bold,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _isRunning ? l10n.taskDone : l10n.startTimer,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    key: const ValueKey<String>('task-timer-secondary-btn'),
                    onPressed: _isSubmitting
                        ? null
                        : (_isRunning
                            ? () => Navigator.of(context).pop(false)
                            : () => _completeTask(fromRunningTimer: false)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.isLightTheme
                          ? brand.cardFill
                          : Colors.white,
                      foregroundColor: context.isLightTheme
                          ? brand.primaryAction
                          : const Color(0xFF3E6153),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      side: BorderSide(
                        color: context.isLightTheme
                            ? brand.primaryAction
                            : Colors.transparent,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: context.radius.lg,
                      ),
                      textStyle: context.typo.title1Bold,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _isRunning ? l10n.exitTask : l10n.markDone,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: context.isLightTheme
                              ? categoryColor.withValues(alpha: 0.14)
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: context.radius.md,
                        ),
                        child: Icon(
                          categoryIcon,
                          color: context.isLightTheme
                              ? categoryColor
                              : Colors.white.withValues(alpha: 0.9),
                          size: 22,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.task.title,
                        textAlign: TextAlign.center,
                        style: context.typo.title1Bold.copyWith(
                          color: context.isLightTheme
                              ? brand.headlineText
                              : context.colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_isRunning)
                        TimerCountdownView(
                          remainingSeconds: _remainingSeconds,
                          totalSeconds: _initialSeconds,
                          isPaused: _isPaused,
                          isCompleted: _isCompleted,
                          onTogglePause: _togglePause,
                          onStop: _stopTimer,
                        )
                      else
                        TimerWheelPicker(
                          totalSeconds: _selectedSeconds,
                          showUnitLabels: false,
                          onChanged: (int seconds) {
                            setState(() => _selectedSeconds = seconds);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
            WsidCelebrationOverlay(controller: _confettiController),
          ],
        ),
      ),
    );
  }
}
