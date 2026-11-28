import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';

/// Figma filter chip: default, selected, or dashed add tile.
class TaskSelectionChip extends StatelessWidget {
  const TaskSelectionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  const TaskSelectionChip.add({
    super.key,
    required this.onTap,
  })  : label = null,
        selected = false;

  final String? label;
  final bool selected;
  final VoidCallback onTap;

  bool get _isAdd => label == null;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;

    if (_isAdd) {
      return Material(
        color: brand.chipAddFill,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: CustomPaint(
            painter: _DashedPillPainter(
              color: brand.chipAddBorder,
              radius: 20,
              strokeWidth: 1.5,
            ),
            child: SizedBox(
              width: 62,
              height: 42,
              child: Center(
                child: Icon(
                  Icons.add,
                  size: 24,
                  color: brand.chipAddIcon,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: selected ? brand.chipSelectedBg : brand.chipUnselectedBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: selected
            ? BorderSide.none
            : BorderSide(color: brand.chipUnselectedBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Text(
            label!,
            style: context.typo.bodyBold.copyWith(
              color: selected ? brand.chipSelectedFg : brand.chipUnselectedFg,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  const _DashedPillPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        inset,
        inset,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    const dashLength = 5.0;
    const gapLength = 4.0;
    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPillPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}
