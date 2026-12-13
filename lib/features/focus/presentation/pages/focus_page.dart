import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/focus/presentation/cubit/focus_cubit.dart';
import 'package:wsidappp/features/focus/presentation/cubit/focus_state.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/timer/timer_countdown_ring.dart';
import 'package:wsidappp/shared/widgets/timer/timer_wheel_picker.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_celebration_overlay.dart';

/// Standalone Focus tab supporting Light & Dark themes with wheel picker,
/// presets, circular countdown ring, and completion notification.
class FocusPage extends StatelessWidget {
  const FocusPage({super.key, this.focusCubit});

  final FocusCubit? focusCubit;

  @override
  Widget build(BuildContext context) {
    if (focusCubit != null) {
      return BlocProvider<FocusCubit>.value(
        value: focusCubit!,
        child: const _FocusView(),
      );
    }
    return BlocProvider<FocusCubit>(
      create: (_) => FocusCubit(),
      child: const _FocusView(),
    );
  }
}

class _FocusView extends StatefulWidget {
  const _FocusView();

  @override
  State<_FocusView> createState() => _FocusViewState();
}

class _FocusViewState extends State<_FocusView> {
  late final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _showCompletionDialog(BuildContext context) async {
    final l10n = context.l10n;
    final FocusCubit cubit = context.read<FocusCubit>();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: context.radius.xl,
          ),
          title: Text(
            l10n.focusSessionComplete,
            textAlign: TextAlign.center,
            style: context.typo.title1Bold.copyWith(
              color: context.isLightTheme
                  ? context.brand.headlineText
                  : context.colors.onSurface,
            ),
          ),
          content: Text(
            l10n.focusSessionCompleteSubtitle,
            textAlign: TextAlign.center,
            style: context.screenSubtitleStyle,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            WsidButton(
              label: l10n.done,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                cubit.dismissCompletion();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return Scaffold(
      backgroundColor: brand.pageBackground,
      appBar: WsidAppBar.main(title: l10n.focus),
      body: BlocConsumer<FocusCubit, FocusState>(
        listenWhen: (FocusState prev, FocusState curr) =>
            !prev.isCompleted && curr.isCompleted,
        listener: (BuildContext context, FocusState _) {
          _confettiController.play();
          try {
            context.read<StreakStatsCubit>().loadStats();
          } catch (_) {}
          _showCompletionDialog(context);
        },
        builder: (BuildContext context, FocusState state) {
          final FocusCubit cubit = context.read<FocusCubit>();
          return SafeArea(
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: <Widget>[
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: state.isRunning
                          ? TimerCountdownView(
                              remainingSeconds: state.remainingSeconds,
                              totalSeconds: state.totalSeconds,
                              isPaused: state.isPaused,
                              isCompleted: state.isCompleted,
                              onTogglePause: () {
                                HapticFeedback.lightImpact();
                                cubit.togglePause();
                              },
                              onStop: () {
                                HapticFeedback.lightImpact();
                                cubit.stop();
                              },
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  l10n.needTimedFocusSession,
                                  textAlign: TextAlign.center,
                                  style: context.typo.title1Bold.copyWith(
                                    fontSize: 20,
                                    color: context.isLightTheme
                                        ? brand.headlineText
                                        : context.colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.setYourPreference,
                                  textAlign: TextAlign.center,
                                  style: context.screenSubtitleStyle.copyWith(
                                    color: brand.mutedText,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                TimerWheelPicker(
                                  totalSeconds: state.selectedSeconds,
                                  showUnitLabels: true,
                                  onChanged: cubit.setDuration,
                                ),
                                const SizedBox(height: 28),
                                SizedBox(
                                  width: double.infinity,
                                  child: WsidButton(
                                    key: const ValueKey<String>(
                                      'focus-start-btn',
                                    ),
                                    label: l10n.start,
                                    size: WsidButtonSize.large,
                                    onPressed: state.selectedSeconds > 0
                                        ? () {
                                            HapticFeedback.mediumImpact();
                                            cubit.start();
                                          }
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                WsidCelebrationOverlay(controller: _confettiController),
              ],
            ),
          );
        },
      ),
    );
  }
}
