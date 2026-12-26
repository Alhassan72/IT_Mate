import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/note_entity.dart';
import '../cubit/notes_cubit.dart';

class NoteFormPage extends StatefulWidget {
  const NoteFormPage({super.key, this.existing});
  final NoteEntity? existing;

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
  late final _bodyCtrl = TextEditingController(text: widget.existing?.body ?? '');
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBackAppBar(
        title: _isEditing ? 'تحرير الملاحظة' : 'إضافة ملاحظة',
        actions: _isEditing
            ? [
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorLight,
                    size: 22.sp,
                  ),
                  onPressed: _confirmDelete,
                ),
              ]
            : null,
      ),
      bottomNavigationBar: AppStickyBottomBar(
        child: AppPrimaryButton(
          label: 'حفظ الملاحظة',
          icon: Icons.save_outlined,
          isLoading: _saving,
          onPressed: _save,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            AppCard(
              child: Column(
                children: [
                  AppTextField(
                    label: 'عنوان الملاحظة',
                    controller: _titleCtrl,
                    hint: 'مثال: جدول صيانة خوادم الطابق الثالث',
                    validator: (v) => Validators.required(v, label: 'عنوان الملاحظة'),
                  ),
                  SizedBox(height: 16.h),
                  AppTextField(
                    label: 'محتوى الملاحظة',
                    controller: _bodyCtrl,
                    hint: 'اكتب تفاصيل الملاحظة أو الأوامر المهمة...',
                    minLines: 8,
                    maxLines: 16,
                    validator: (v) => Validators.required(v, label: 'محتوى الملاحظة'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<NotesCubit>().saveNote(
          existing: widget.existing,
          title: _titleCtrl.text,
          body: _bodyCtrl.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      AppSnackBar.show(context, AppStrings.savedSuccess, type: SnackBarType.success);
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: AppStrings.confirmDeleteTitle,
      message: AppStrings.deleteIrreversible,
    );
    if (!confirmed || !mounted) return;
    final ok = await context.read<NotesCubit>().deleteNote(widget.existing!.id);
    if (!mounted) return;
    if (ok) {
      AppSnackBar.show(context, AppStrings.deletedSuccess, type: SnackBarType.success);
      Navigator.of(context).pop(true);
    }
  }
}
