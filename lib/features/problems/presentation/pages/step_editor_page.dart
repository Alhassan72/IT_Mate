import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';
import '../widgets/annotation_models.dart';
import '../widgets/step_image_attachment_card.dart';
import 'image_annotation_page.dart';

class StepEditorPage extends StatefulWidget {
  const StepEditorPage({
    super.key,
    required this.stepOrder,
    required this.step,
    required this.imageStorage,
  });

  final int stepOrder;
  final ProblemStepEntity step;
  final ImageStorageService imageStorage;

  @override
  State<StepEditorPage> createState() => _StepEditorPageState();
}

class _StepEditorPageState extends State<StepEditorPage> {
  final _picker = ImagePicker();
  final _uuid = const Uuid();
  late final _titleCtrl = TextEditingController(text: widget.step.title ?? '');
  late final _descCtrl = TextEditingController(text: widget.step.description);
  late final _notesCtrl = TextEditingController(text: widget.step.notes ?? '');
  late final _images = List<StepImageEntity>.from(widget.step.images);

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBackAppBar(
        title: 'الخطوة رقم ${widget.stepOrder}',
        actions: [Padding(padding: EdgeInsetsDirectional.only(end: 14.w), child: const Center(child: AppBadge(label: 'قيد التحرير', backgroundColor: AppColors.secondaryContainerLight, textColor: AppColors.secondaryLight)))],
      ),
      bottomNavigationBar: AppStickyBottomBar(child: AppPrimaryButton(label: 'حفظ الخطوة', icon: Icons.save_outlined, onPressed: _save)),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          AppCard(child: AppTextField(label: 'عنوان الخطوة (اختياري)', controller: _titleCtrl, hint: 'مثال: تعديل منفذ TCP/IP')),
          SizedBox(height: 12.h),
          AppCard(child: AppTextField(label: 'وصف الخطوة', controller: _descCtrl, hint: 'اشرح الخطوة بالتفصيل...', minLines: 4, maxLines: 10)),
          SizedBox(height: 12.h),
          for (int i = 0; i < _images.length; i++) ...[
            StepImageAttachmentCard(image: _images[i], onAnnotate: () => _annotate(i), onDelete: () => setState(() => _images.removeAt(i))),
            SizedBox(height: 12.h),
          ],
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText('إضافة صور داخل هذه الخطوة', style: AppTextStyles.labelLg),
                SizedBox(height: 10.h),
                Row(children: [
                  Expanded(child: AppActionButton(label: 'من المعرض', icon: Icons.photo_library_outlined, backgroundColor: AppColors.secondaryContainerLight, foregroundColor: AppColors.secondaryLight, onTap: () => _pick(ImageSource.gallery))),
                  SizedBox(width: 10.w),
                  Expanded(child: AppActionButton(label: 'الكاميرا', icon: Icons.photo_camera_outlined, backgroundColor: AppColors.secondaryContainerLight, foregroundColor: AppColors.secondaryLight, onTap: () => _pick(ImageSource.camera))),
                ]),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          AppCard(child: AppTextField(label: 'ملاحظة إضافية (اختياري)', controller: _notesCtrl, hint: 'مثال: أعد تشغيل خدمة Print Spooler.', minLines: 2, maxLines: 5)),
        ],
      ),
    );
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    final saved = await widget.imageStorage.saveOriginalImage(File(picked.path));
    setState(() => _images.add(StepImageEntity(id: _uuid.v4(), stepId: widget.step.id, originalPath: saved, sortOrder: _images.length)));
  }

  Future<void> _annotate(int i) async {
    final im = _images[i];
    final result = await Navigator.of(context).push<AnnotationSaveResult>(
      MaterialPageRoute(
        builder: (_) => ImageAnnotationPage(
          originalPath: im.originalPath,
          existingAnnotatedPath: im.annotatedPath,
          initialAnnotationsJson: im.annotationsJson,
          imageStorage: widget.imageStorage,
        ),
      ),
    );
    if (result != null) {
      setState(() => _images[i] = im.copyWith(
            annotatedPath: result.annotatedPath,
            annotationsJson: result.annotationsJson,
          ));
    }
  }

  void _save() => Navigator.of(context).pop(widget.step.copyWith(
        title: _titleCtrl.text.trim().isEmpty ? null : _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        images: _images,
      ));
}
