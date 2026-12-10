import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/content.dart';
import '../theme/comic_theme.dart';

/// 六维雷达图，漫画风：粗线、硬边、填充半透明色。
class RadarChart extends StatelessWidget {
  final Map<String, int> scores;
  final Map<String, int>? baseline;
  final Color color;
  final double size;

  const RadarChart({
    super.key,
    required this.scores,
    this.baseline,
    this.color = ComicColors.pink,
    this.size = 240,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarPainter(scores: scores, baseline: baseline, color: color),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final Map<String, int> scores;
  final Map<String, int>? baseline;
  final Color color;

  _RadarPainter({
    required this.scores,
    required this.baseline,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 30;
    final n = kDimKeys.length;

    Offset pointFor(int index, double value) {
      final angle = -math.pi / 2 + (2 * math.pi * index / n);
      return center + Offset(math.cos(angle), math.sin(angle)) * radius * value;
    }

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ComicColors.ink.withValues(alpha: 0.25);

    for (final level in [0.25, 0.5, 0.75, 1.0]) {
      final path = Path();
      for (var i = 0; i < n; i++) {
        final p = pointFor(i, level);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < n; i++) {
      canvas.drawLine(center, pointFor(i, 1), gridPaint);
    }

    if (baseline != null) {
      _drawPolygon(canvas, baseline!, pointFor, n,
          fill: ComicColors.ink.withValues(alpha: 0.08),
          stroke: ComicColors.ink.withValues(alpha: 0.4),
          strokeWidth: 1.5);
    }

    _drawPolygon(canvas, scores, pointFor, n,
        fill: color.withValues(alpha: 0.45),
        stroke: ComicColors.ink,
        strokeWidth: 3);

    for (var i = 0; i < n; i++) {
      final v = (scores[kDimKeys[i]] ?? 0) / 100;
      final p = pointFor(i, v);
      canvas.drawCircle(p, 5, Paint()..color = ComicColors.ink);
      canvas.drawCircle(p, 2.5, Paint()..color = ComicColors.white);
    }

    final labelStyle = const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w900,
      color: ComicColors.ink,
    );
    for (var i = 0; i < n; i++) {
      final p = pointFor(i, 1.22);
      final label = kDimNames[kDimKeys[i]]!;
      final tp = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy - tp.height / 2));
    }
  }

  void _drawPolygon(
    Canvas canvas,
    Map<String, int> values,
    Offset Function(int, double) pointFor,
    int n, {
    required Color fill,
    required Color stroke,
    required double strokeWidth,
  }) {
    final path = Path();
    for (var i = 0; i < n; i++) {
      final v = ((values[kDimKeys[i]] ?? 0) / 100).clamp(0.0, 1.0);
      final p = pointFor(i, v);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) =>
      oldDelegate.scores != scores || oldDelegate.baseline != baseline;
}

/// 六维的条形展示，用于结果页下方给出可读的数值。
class DimBars extends StatelessWidget {
  final Map<String, int> scores;
  final Color color;

  const DimBars({super.key, required this.scores, this.color = ComicColors.cyan});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final key in kDimKeys)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 62,
                  child: Text(
                    kDimNames[key]!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                    ),
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 18,
                        decoration: BoxDecoration(
                          color: ComicColors.white,
                          border: Border.all(color: ComicColors.ink, width: 2.5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: ((scores[key] ?? 0) / 100).clamp(0.0, 1.0),
                        child: Container(
                          height: 18,
                          decoration: BoxDecoration(
                            color: color,
                            border: Border.all(color: ComicColors.ink, width: 2.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 34,
                  child: Text(
                    '${scores[key] ?? 0}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
