import 'dart:ui' as ui;

import 'package:shadcn_flutter/shadcn_flutter.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../models/exam_analytics_state.dart';

/// Pure CustomPainter line chart for TOEIC Full Test trend (Total, LC, RC).
class ExamAnalyticsScoreChart extends StatelessWidget {
  final List<ExamScorePoint> points;
  final int targetScore;

  const ExamAnalyticsScoreChart({
    super.key,
    required this.points,
    required this.targetScore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final totalColor = theme.colorScheme.primary;
    final listeningColor = colors.info;
    final readingColor = colors.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 172,
          child: CustomPaint(
            painter: _ScoreTrendPainter(
              points: points,
              targetScore: targetScore,
              totalColor: totalColor,
              listeningColor: listeningColor,
              readingColor: readingColor,
              gridColor: colors.borderHairline,
              labelColor: theme.colorScheme.mutedForeground,
              targetColor: colors.warning,
            ),
          ),
        ),
        AppGaps.v8,
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            _LegendDot(
              color: totalColor,
              label: l10n.examAnalyticsTotalShort,
            ),
            _LegendDot(
              color: listeningColor,
              label: l10n.examAnalyticsListeningShort,
            ),
            _LegendDot(
              color: readingColor,
              label: l10n.examAnalyticsReadingShort,
            ),
            _LegendDot(
              color: colors.warning,
              label: l10n.examAnalyticsTargetLine(targetScore),
              isDashed: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;

  const _LegendDot({
    required this.color,
    required this.label,
    this.isDashed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isDashed ? 12 : 8,
          height: isDashed ? 2 : 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.borderFull,
          ),
        ),
        AppGaps.h4,
        Text(
          label,
          style: context.textStyles.xSmallMuted,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ScoreTrendPainter extends CustomPainter {
  final List<ExamScorePoint> points;
  final int targetScore;
  final Color totalColor;
  final Color listeningColor;
  final Color readingColor;
  final Color gridColor;
  final Color labelColor;
  final Color targetColor;

  const _ScoreTrendPainter({
    required this.points,
    required this.targetScore,
    required this.totalColor,
    required this.listeningColor,
    required this.readingColor,
    required this.gridColor,
    required this.labelColor,
    required this.targetColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 34.0;
    const rightPad = 10.0;
    const topPad = 10.0;
    const bottomPad = 20.0;

    final chartW = (size.width - leftPad - rightPad).clamp(1.0, size.width);
    final chartH = (size.height - topPad - bottomPad).clamp(1.0, size.height);

    double yFor(num score) {
      final ratio = (score.clamp(0, 990)) / 990.0;
      return topPad + chartH * (1.0 - ratio);
    }

    double xFor(int index) {
      if (points.length <= 1) return leftPad + chartW / 2;
      return leftPad + (chartW * index) / (points.length - 1);
    }

    // Horizontal reference grid lines (0, 495, 990)
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final tick in const [0, 495, 990]) {
      final y = yFor(tick);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      _drawText(
        canvas,
        '$tick',
        Offset(0, y - 6),
        color: labelColor,
        maxWidth: leftPad - 4,
        align: TextAlign.right,
      );
    }

    // Dashed target score line
    final targetY = yFor(targetScore);
    final targetPaint = Paint()
      ..color = targetColor.withValues(alpha: 0.85)
      ..strokeWidth = 1.4;
    const dashW = 5.0;
    const gapW = 4.0;
    var dx = leftPad;
    while (dx < leftPad + chartW) {
      final endX = (dx + dashW).clamp(leftPad, leftPad + chartW);
      canvas.drawLine(
        Offset(dx, targetY),
        Offset(endX, targetY),
        targetPaint,
      );
      dx += dashW + gapW;
    }

    if (points.isEmpty) return;

    void drawSeries(
      List<int> values,
      Color color, {
      required double strokeWidth,
      required double dotRadius,
    }) {
      final linePaint = Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (values.length >= 2) {
        final path = Path();
        for (var i = 0; i < values.length; i++) {
          final p = Offset(xFor(i), yFor(values[i]));
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        canvas.drawPath(path, linePaint);
      }

      final dotPaint = Paint()..color = color;
      for (var i = 0; i < values.length; i++) {
        canvas.drawCircle(Offset(xFor(i), yFor(values[i])), dotRadius, dotPaint);
      }
    }

    drawSeries(
      [for (final p in points) p.listeningScaled],
      listeningColor.withValues(alpha: 0.75),
      strokeWidth: 1.6,
      dotRadius: 2.5,
    );
    drawSeries(
      [for (final p in points) p.readingScaled],
      readingColor.withValues(alpha: 0.75),
      strokeWidth: 1.6,
      dotRadius: 2.5,
    );
    drawSeries(
      [for (final p in points) p.totalScaled],
      totalColor,
      strokeWidth: 2.4,
      dotRadius: 3.5,
    );

    // Date labels (first and last)
    final firstDate = _shortDate(points.first.submittedAt);
    _drawText(
      canvas,
      firstDate,
      Offset(leftPad, topPad + chartH + 4),
      color: labelColor,
      maxWidth: 60,
      align: TextAlign.left,
    );
    if (points.length >= 2) {
      final lastDate = _shortDate(points.last.submittedAt);
      _drawText(
        canvas,
        lastDate,
        Offset(leftPad + chartW - 60, topPad + chartH + 4),
        color: labelColor,
        maxWidth: 60,
        align: TextAlign.right,
      );
    }
  }

  String _shortDate(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day}/${local.month}';
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset, {
    required Color color,
    required double maxWidth,
    required TextAlign align,
  }) {
    final builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        fontSize: AppTypography.sub,
        textAlign: align,
        maxLines: 1,
      ),
    )
      ..pushStyle(ui.TextStyle(color: color))
      ..addText(text);
    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: maxWidth));
    canvas.drawParagraph(paragraph, offset);
  }

  @override
  bool shouldRepaint(covariant _ScoreTrendPainter old) {
    return old.points != points ||
        old.targetScore != targetScore ||
        old.totalColor != totalColor ||
        old.gridColor != gridColor;
  }
}
