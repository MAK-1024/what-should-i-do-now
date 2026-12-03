import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

/// Dashed "add category" grid cell matching the Sage Green soft-card design.
class CategoryAddGridCard extends StatelessWidget {
  const CategoryAddGridCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final BorderRadius borderRadius = BorderRadius.circular(18);
    final Color fillColor = AppColors.primary.withValues(alpha: 0.08);
    final Color strokeColor = AppColors.primary.withValues(alpha: 0.45);

    return Material(
      color: fillColor,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            radius: 18,
            strokeColor: strokeColor,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.dashboard_customize_outlined,
                  size: 28,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.addCategory,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.radius,
    required this.strokeColor,
  });

  final double radius;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final Paint paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final Path path = Path()..addRRect(rrect);
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      const double dash = 6;
      const double gap = 4;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dash),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor;
}
