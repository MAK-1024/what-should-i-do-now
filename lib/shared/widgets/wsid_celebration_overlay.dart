import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';

/// Shared explosive confetti burst matching the Decide task-pick celebration.
class WsidCelebrationOverlay extends StatelessWidget {
  const WsidCelebrationOverlay({
    super.key,
    required this.controller,
    this.alignment = Alignment.center,
  });

  final ConfettiController controller;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: ConfettiWidget(
          confettiController: controller,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 25,
          maxBlastForce: 25,
          minBlastForce: 8,
          emissionFrequency: 0.05,
          gravity: 0.15,
          colors: const <Color>[
            AppColors.primary,
            AppColors.primaryLight,
            AppColors.primaryDark,
            AppColors.accent,
            Color(0xFF2A9D8F),
            Color(0xFFE76F51),
            Color(0xFFF4A261),
            Colors.amber,
          ],
        ),
      ),
    );
  }
}
