import 'dart:convert';
import 'package:flutter/material.dart';

enum AnnotationTool { freehand, arrow, rect, circle, highlight, text }

class AnnotationSaveResult {
  const AnnotationSaveResult({
    required this.annotatedPath,
    required this.annotationsJson,
  });

  final String annotatedPath;
  final String annotationsJson;
}

class AnnotationShape {
  const AnnotationShape({
    required this.tool,
    required this.color,
    required this.points,
    this.strokeWidth = 4.0,
    this.text,
  });

  final AnnotationTool tool;
  final Color color;
  final List<Offset> points;
  final double strokeWidth;
  final String? text;

  AnnotationShape copyWith({List<Offset>? points, String? text}) =>
      AnnotationShape(
        tool: tool,
        color: color,
        points: points ?? this.points,
        strokeWidth: strokeWidth,
        text: text ?? this.text,
      );

  Map<String, dynamic> toJson() => {
        'tool': tool.name,
        'color': color.toARGB32(),
        'strokeWidth': strokeWidth,
        'text': text,
        'points': [for (final p in points) {'x': p.dx, 'y': p.dy}],
      };

  factory AnnotationShape.fromJson(Map<String, dynamic> map) {
    final toolName = map['tool'] as String? ?? 'freehand';
    final tool = AnnotationTool.values.firstWhere(
      (e) => e.name == toolName,
      orElse: () => AnnotationTool.freehand,
    );
    final rawPoints = (map['points'] as List<dynamic>?) ?? const [];
    return AnnotationShape(
      tool: tool,
      color: Color((map['color'] as int?) ?? 0xFFEA580C),
      strokeWidth: (map['strokeWidth'] as num?)?.toDouble() ?? 4.0,
      text: map['text'] as String?,
      points: [
        for (final pt in rawPoints)
          Offset(
            ((pt as Map<String, dynamic>)['x'] as num).toDouble(),
            (pt['y'] as num).toDouble(),
          ),
      ],
    );
  }

  static String encodeList(List<AnnotationShape> shapes) =>
      jsonEncode([for (final s in shapes) s.toJson()]);

  static List<AnnotationShape> decodeList(String? jsonStr) {
    if (jsonStr == null || jsonStr.trim().isEmpty) return [];
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return [
        for (final item in list)
          AnnotationShape.fromJson(item as Map<String, dynamic>),
      ];
    } catch (_) {
      return [];
    }
  }
}
