import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

/// Circular progress ring with centered countdown text and Pause/Stop controls.
class TimerCountdownView extends StatelessWidget {
  const TimerCountdownView({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.isPaused,
    this.isCompleted = false,
    required this.onTogglePause,
    required this.onStop,
  });

  final int remainingSeconds;
  final int totalSeconds;
  final bool isPaused;
  final bool isCompleted;
  final VoidCallback onTogglePause;
  final VoidCallback onStop;

  double get _progress {
    if (totalSeconds <= 0) return 0;
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  static String formatCountdown(int seconds) {
    final int safe = seconds < 0 ? 0 : seconds;
    final int h = safe ~/ 3600;
    final int m = (safe % 3600) ~/ 60;
    final int s = safe % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:'
          '${m.toString().padLeft(2, '0')}:'
          '${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isLight = context.isLightTheme;
    final Color ringColor = isLight
        ? context.brand.primaryAction
        : const Color(0xFF6B9485);
    final Color trackColor = isLight
        ? context.brand.primaryAction.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.14);
    final Color timeTextColor = isLight
        ? context.brand.headlineText
        : context.colors.onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 1.0, end: isCompleted ? 1.06 : 1.0),
          duration: const Duration(milliseconds: 550),
          curve: Curves.elasticOut,
          builder: (BuildContext context, double scale, Widget? child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: SizedBox(
            width: 240,
            height: 240,
            child: CustomPaint(
              painter: _RingPainter(
                progress: _progress,
                ringColor: ringColor,
                trackColor: trackColor,
              ),
              child: Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    formatCountdown(remainingSeconds),
                    style: TextStyle(
                      fontSize: remainingSeconds >= 3600 ? 36 : 44,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                      color: timeTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 36),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _ControlSquareButton(
              key: const ValueKey<String>('timer-pause-resume-btn'),
              icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              label: isPaused ? l10n.resume : l10n.pause,
              onTap: onTogglePause,
            ),
            const SizedBox(width: 64),
            _ControlSquareButton(
              key: const ValueKey<String>('timer-stop-btn'),
              icon: Icons.stop_rounded,
              label: l10n.stop,
              onTap: onStop,
            ),
          ],
        ),
      ],
    );
  }
}

class _ControlSquareButton extends StatelessWidget {
  const _ControlSquareButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = context.isLightTheme;
    final Color boxColor = isLight
        ? context.brand.primaryAction.withValues(alpha: 0.75)
        : const Color(0xFF354A3F);
    final Color labelColor = isLight
        ? context.brand.primaryAction
        : Colors.white.withValues(alpha: 0.85);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Material(
          color: boxColor,
          borderRadius: context.radius.md,
          child: InkWell(
            onTap: onTap,
            borderRadius: context.radius.md,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(icon, color: Colors.white, size: 28),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: context.typo.bodyBold.copyWith(color: labelColor),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.ringColor,
    required this.trackColor,
  });

  final double progress;
  final Color ringColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 6.5;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final Paint progressPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.trackColor != trackColor;
}
