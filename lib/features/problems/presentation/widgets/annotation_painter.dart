import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'annotation_models.dart';

class AnnotationPainter extends CustomPainter {
  const AnnotationPainter({required this.shapes, this.activeShape});

  final List<AnnotationShape> shapes;
  final AnnotationShape? activeShape;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in shapes) {
      _drawShape(canvas, s);
    }
    if (activeShape != null) {
      _drawShape(canvas, activeShape!);
    }
  }

  void _drawShape(Canvas canvas, AnnotationShape s) {
    if (s.points.isEmpty) return;
    final paint = Paint()
      ..color = s.tool == AnnotationTool.highlight
          ? s.color.withValues(alpha: 0.35)
          : s.color
      ..strokeWidth = s.tool == AnnotationTool.highlight ? 18 : s.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    switch (s.tool) {
      case AnnotationTool.freehand:
      case AnnotationTool.highlight:
        final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
        for (int i = 1; i < s.points.length; i++) {
          path.lineTo(s.points[i].dx, s.points[i].dy);
        }
        canvas.drawPath(path, paint);
      case AnnotationTool.rect:
        canvas.drawRect(Rect.fromPoints(s.points.first, s.points.last), paint);
      case AnnotationTool.circle:
        canvas.drawOval(Rect.fromPoints(s.points.first, s.points.last), paint);
      case AnnotationTool.arrow:
        _drawArrow(canvas, s.points.first, s.points.last, paint);
      case AnnotationTool.text:
        _drawLabel(canvas, s.points.first, s.text ?? '', s.color);
    }
  }

  void _drawArrow(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    canvas.drawLine(p1, p2, paint);
    final angle = math.atan2(p2.dy - p1.dy, p2.dx - p1.dx);
    const arrowLen = 18.0;
    const spread = 0.45;
    final path = Path()
      ..moveTo(p2.dx, p2.dy)
      ..lineTo(p2.dx - arrowLen * math.cos(angle - spread),
          p2.dy - arrowLen * math.sin(angle - spread))
      ..moveTo(p2.dx, p2.dy)
      ..lineTo(p2.dx - arrowLen * math.cos(angle + spread),
          p2.dy - arrowLen * math.sin(angle + spread));
    canvas.drawPath(path, paint);
  }

  void _drawLabel(Canvas canvas, Offset pos, String text, Color color) {
    if (text.trim().isEmpty) return;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pos.dx - 8, pos.dy - 6, tp.width + 16, tp.height + 12),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, Paint()..color = color);
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant AnnotationPainter oldDelegate) =>
      oldDelegate.shapes != shapes || oldDelegate.activeShape != activeShape;
}
