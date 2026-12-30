import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Theme-aware paper, ink, and spiral ring palette for Daily Reflection & Freeform Notebook.
class NotebookPaperTheme {
  const NotebookPaperTheme({
    required this.paper,
    required this.paperBorder,
    required this.ruledLine,
    required this.marginLine,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.warningAccent,
    required this.badgeBg,
    required this.badgeText,
    required this.ringHole,
    required this.ringWire,
    required this.ringHighlight,
    required this.flipShadowMaxAlpha,
  });

  final Color paper;
  final Color paperBorder;
  final Color ruledLine;
  final Color marginLine;
  final Color ink;
  final Color inkMuted;
  final Color accent;
  final Color warningAccent;
  final Color badgeBg;
  final Color badgeText;
  final Color ringHole;
  final Color ringWire;
  final Color ringHighlight;
  final double flipShadowMaxAlpha;

  static const double lineSpacing = 26.0;

  static const NotebookPaperTheme light = NotebookPaperTheme(
    paper: Color(0xFFFAF4E6),
    paperBorder: Color(0xFFE5DCC8),
    ruledLine: Color(0xFFE3DAC7),
    marginLine: Color(0xFFE2A4A4),
    ink: Color(0xFF1F2A24),
    inkMuted: Color(0xFF5A655F),
    accent: Color(0xFF3E6356),
    warningAccent: Color(0xFFD97706),
    badgeBg: Color(0x2452796F),
    badgeText: Color(0xFF3E6356),
    ringHole: Color(0xFF423D38),
    ringWire: Color(0xFF5C5752),
    ringHighlight: Color(0xFFBDB6AE),
    flipShadowMaxAlpha: 0.20,
  );

  static const NotebookPaperTheme dark = NotebookPaperTheme(
    paper: Color(0xFF232624),
    paperBorder: Color(0xFF38403B),
    ruledLine: Color(0xFF313733),
    marginLine: Color(0xFF8F5B5B),
    ink: Color(0xFFEDF2EE),
    inkMuted: Color(0xFFA8B3AC),
    accent: Color(0xFF9EC2AD),
    warningAccent: Color(0xFFF59E0B),
    badgeBg: Color(0x3376A08A),
    badgeText: Color(0xFF9EC2AD),
    ringHole: Color(0xFF141715),
    ringWire: Color(0xFF8B948E),
    ringHighlight: Color(0xFFC9D1CC),
    flipShadowMaxAlpha: 0.28,
  );

  static NotebookPaperTheme of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

/// Legacy static constants preserved for any light-only callers.
abstract final class NotebookPaperColors {
  static const Color paper = Color(0xFFFAF4E6);
  static const Color paperBorder = Color(0xFFE5DCC8);
  static const Color ruledLine = Color(0xFFE3DAC7);
  static const Color marginLine = Color(0xFFE2A4A4);
  static const Color inkDark = Color(0xFF1F2A24);
  static const Color inkMuted = Color(0xFF5A655F);
  static const double lineSpacing = NotebookPaperTheme.lineSpacing;
}

/// Draws ruled paper with horizontal lines and a vertical margin line.
class NotebookPaperPainter extends CustomPainter {
  const NotebookPaperPainter({
    required this.isRtl,
    this.theme = NotebookPaperTheme.light,
    this.firstLineOffset = 52.0,
    this.lineSpacing = NotebookPaperTheme.lineSpacing,
  });

  final bool isRtl;
  final NotebookPaperTheme theme;
  final double firstLineOffset;
  final double lineSpacing;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bgPaint = Paint()..color = theme.paper;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final Paint linePaint = Paint()
      ..color = theme.ruledLine
      ..strokeWidth = 1.0;

    for (double y = firstLineOffset; y < size.height - 16; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    final Paint marginPaint = Paint()
      ..color = theme.marginLine.withValues(alpha: 0.72)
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
      oldDelegate.theme.paper != theme.paper ||
      oldDelegate.theme.ruledLine != theme.ruledLine ||
      oldDelegate.firstLineOffset != firstLineOffset ||
      oldDelegate.lineSpacing != lineSpacing;
}

/// Draws spiral wire binding rings along the top edge of a notebook page.
class SpiralRingsPainter extends CustomPainter {
  const SpiralRingsPainter({
    this.theme = NotebookPaperTheme.light,
  });

  final NotebookPaperTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    const int ringCount = 13;
    final double step = size.width / (ringCount + 1);

    final Paint holePaint = Paint()..color = theme.ringHole;
    final Paint wirePaint = Paint()
      ..color = theme.ringWire
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    final Paint highlightPaint = Paint()
      ..color = theme.ringHighlight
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
  bool shouldRepaint(covariant SpiralRingsPainter oldDelegate) =>
      oldDelegate.theme.ringWire != theme.ringWire ||
      oldDelegate.theme.ringHole != theme.ringHole;
}
