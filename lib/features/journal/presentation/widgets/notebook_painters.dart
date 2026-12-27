import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Warm ivory paper & ink palette shared by Daily Reflection and Freeform Notebook.
abstract final class NotebookPaperColors {
  static const Color paper = Color(0xFFFAF4E6);
  static const Color paperBorder = Color(0xFFE5DCC8);
  static const Color ruledLine = Color(0xFFE3DAC7);
  static const Color marginLine = Color(0xFFE2A4A4);
  static const Color inkDark = Color(0xFF1F2A24);
  static const Color inkMuted = Color(0xFF5A655F);
  static const double lineSpacing = 26.0;
}

/// Draws warm ivory paper with horizontal ruled lines and a vertical margin line.
class NotebookPaperPainter extends CustomPainter {
  const NotebookPaperPainter({
    required this.isRtl,
    this.firstLineOffset = 52.0,
    this.lineSpacing = NotebookPaperColors.lineSpacing,
  });

  final bool isRtl;
  final double firstLineOffset;
  final double lineSpacing;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bgPaint = Paint()..color = NotebookPaperColors.paper;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final Paint linePaint = Paint()
      ..color = NotebookPaperColors.ruledLine
      ..strokeWidth = 1.0;

    for (double y = firstLineOffset; y < size.height - 16; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final Paint marginPaint = Paint()
      ..color = NotebookPaperColors.marginLine.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    final double marginX = isRtl ? size.width - 36 : 36;
    canvas.drawLine(
      Offset(marginX, 0),
      Offset(marginX, size.height),
      marginPaint,
    );
  }

  @override
  bool shouldRepaint(covariant NotebookPaperPainter oldDelegate) =>
      oldDelegate.isRtl != isRtl ||
      oldDelegate.firstLineOffset != firstLineOffset ||
      oldDelegate.lineSpacing != lineSpacing;
}

/// Draws spiral wire binding rings along the top edge of a notebook page.
class SpiralRingsPainter extends CustomPainter {
  const SpiralRingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const int ringCount = 13;
    final double step = size.width / (ringCount + 1);

    final Paint holePaint = Paint()..color = const Color(0xFF423D38);
    final Paint wirePaint = Paint()
      ..color = const Color(0xFF5C5752)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    final Paint highlightPaint = Paint()
      ..color = const Color(0xFFBDB6AE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    for (int i = 1; i <= ringCount; i++) {
      final double x = step * i;
      canvas.drawCircle(Offset(x, size.height - 4), 3.6, holePaint);

      final Rect arch = Rect.fromCenter(
        center: Offset(x, size.height - 7),
        width: 10,
        height: 22,
      );
      canvas.drawArc(arch, math.pi, math.pi, false, wirePaint);
      canvas.drawArc(
        arch.deflate(1),
        3.3,
        2.5,
        false,
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
