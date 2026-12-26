import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../widgets/annotation_models.dart';
import '../widgets/annotation_painter.dart';
import '../widgets/annotation_tool_bar.dart';

class ImageAnnotationPage extends StatefulWidget {
  const ImageAnnotationPage({
    super.key,
    required this.originalPath,
    required this.imageStorage,
    this.existingAnnotatedPath,
    this.initialAnnotationsJson,
  });

  final String originalPath;
  final String? existingAnnotatedPath;
  final String? initialAnnotationsJson;
  final ImageStorageService imageStorage;

  @override
  State<ImageAnnotationPage> createState() => _ImageAnnotationPageState();
}

class _ImageAnnotationPageState extends State<ImageAnnotationPage> {
  final _boundaryKey = GlobalKey();
  late final _shapes = AnnotationShape.decodeList(widget.initialAnnotationsJson);
  final _redoStack = <AnnotationShape>[];
  AnnotationShape? _active;
  AnnotationTool _tool = AnnotationTool.arrow;
  Color _color = AppColors.annotationColors.first;
  double _zoom = 1.0;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
        title: AppText('محرر التحديد', style: AppTextStyles.titleMd, color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.undo_rounded), onPressed: _shapes.isEmpty ? null : () => setState(() => _redoStack.add(_shapes.removeLast()))),
          IconButton(icon: const Icon(Icons.redo_rounded), onPressed: _redoStack.isEmpty ? null : () => setState(() => _shapes.add(_redoStack.removeLast()))),
          Padding(
            padding: EdgeInsetsDirectional.only(end: 10.w, start: 4.w),
            child: FilledButton.icon(onPressed: _saving ? null : _save, style: FilledButton.styleFrom(backgroundColor: AppColors.blue), icon: const Icon(Icons.check_rounded, size: 18), label: const Text('حفظ')),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.navy.withValues(alpha: 0.7),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
            child: Row(children: [
              AppText('تُحفظ النسخة الأصلية تلقائياً', style: AppTextStyles.labelSm, color: Colors.white70),
              const Spacer(),
              IconButton(icon: const Icon(Icons.zoom_out_rounded, color: Colors.white), onPressed: () => setState(() => _zoom = (_zoom - 0.25).clamp(1.0, 3.0))),
              AppText('${(_zoom * 100).round()}%', style: AppTextStyles.labelMd, color: Colors.white),
              IconButton(icon: const Icon(Icons.zoom_in_rounded, color: Colors.white), onPressed: () => setState(() => _zoom = (_zoom + 0.25).clamp(1.0, 3.0))),
            ]),
          ),
          Expanded(
            child: Center(
              child: Transform.scale(
                scale: _zoom,
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: GestureDetector(
                    onPanStart: _onStart,
                    onPanUpdate: (d) => _active == null ? null : setState(() => _active = _active!.copyWith(points: [..._active!.points, d.localPosition])),
                    onPanEnd: (_) => _active == null ? null : setState(() { _shapes.add(_active!); _active = null; }),
                    child: Stack(children: [Image.file(File(widget.originalPath), fit: BoxFit.contain), Positioned.fill(child: CustomPaint(painter: AnnotationPainter(shapes: _shapes, activeShape: _active)))]),
                  ),
                ),
              ),
            ),
          ),
          AnnotationToolBar(
            selectedColor: _color,
            selectedTool: _tool,
            onColorChanged: (c) => setState(() => _color = c),
            onToolChanged: (t) => setState(() => _tool = t),
          ),
        ],
      ),
    );
  }

  Future<void> _onStart(DragStartDetails d) async {
    if (_tool == AnnotationTool.text) {
      final ctrl = TextEditingController();
      final text = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('إضافة نص توضيحي'), content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'اكتب الملاحظة هنا')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('إضافة'))]));
      if (text == null || text.trim().isEmpty) return;
      setState(() { _redoStack.clear(); _shapes.add(AnnotationShape(tool: AnnotationTool.text, color: _color, points: [d.localPosition], text: text.trim())); });
      return;
    }
    setState(() { _redoStack.clear(); _active = AnnotationShape(tool: _tool, color: _color, points: [d.localPosition]); });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      final savedPath = await widget.imageStorage.saveAnnotatedBytes(data.buffer.asUint8List(), existingPath: widget.existingAnnotatedPath);
      if (mounted) {
        Navigator.pop(
          context,
          AnnotationSaveResult(
            annotatedPath: savedPath,
            annotationsJson: AnnotationShape.encodeList(_shapes),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
