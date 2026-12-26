import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';
import '../cubit/problems_cubit.dart';
import '../widgets/problem_basic_info_card.dart';
import '../widgets/problem_form_step_card.dart';
import 'step_editor_page.dart';

class ProblemFormPage extends StatefulWidget {
  const ProblemFormPage({super.key, required this.imageStorage, this.existing});
  final ImageStorageService imageStorage;
  final ProblemEntity? existing;

  @override
  State<ProblemFormPage> createState() => _ProblemFormPageState();
}

class _ProblemFormPageState extends State<ProblemFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();
  late final _problemId = widget.existing?.id ?? _uuid.v4();
  late final _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
  late final _descCtrl = TextEditingController(text: widget.existing?.description ?? '');
  late final _tags = List<String>.from(widget.existing?.tags ?? []);
  late final _steps = List<ProblemStepEntity>.from(widget.existing?.steps ?? []);
  String? _categoryId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final cats = context.read<ProblemsCubit>().state.categories;
    _categoryId = widget.existing?.categoryId ?? (cats.isNotEmpty ? cats.first.id : null);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBackAppBar(
        title: widget.existing == null ? 'إضافة مشكلة جديدة' : 'تعديل المشكلة',
        actions: [TextButton(onPressed: _saving ? null : _save, child: const Text(AppStrings.save))],
      ),
      bottomNavigationBar: AppStickyBottomBar(
        child: AppPrimaryButton(label: 'حفظ المشكلة والخطوات', icon: Icons.check_circle_outline_rounded, isLoading: _saving, onPressed: _save),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            ProblemBasicInfoCard(
              titleCtrl: _titleCtrl, descCtrl: _descCtrl, categoryId: _categoryId, tags: _tags,
              onCategoryChanged: (v) => setState(() => _categoryId = v),
              onAddTag: _addTag,
              onRemoveTag: (t) => setState(() => _tags.remove(t)),
            ),
            SizedBox(height: 18.h),
            AppSectionHeader(title: 'خطوات الحل', trailingLabel: '${_steps.length} خطوات مضافة'),
            SizedBox(height: 10.h),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _steps.length,
              onReorderItem: (o, n) => setState(() => _steps.insert(n, _steps.removeAt(o))),
              itemBuilder: (_, i) => ProblemFormStepCard(
                key: ValueKey(_steps[i].id), index: i, step: _steps[i],
                onEdit: () => _editStep(i),
                onDelete: () => setState(() => _steps.removeAt(i)),
              ),
            ),
            SizedBox(height: 10.h),
            AppActionButton(label: '+ إضافة خطوة جديدة', icon: Icons.add_rounded, backgroundColor: AppColors.secondaryContainerLight, foregroundColor: AppColors.secondaryLight, height: 46, onTap: _addStep),
          ],
        ),
      ),
    );
  }

  Future<void> _addStep() async {
    final draft = ProblemStepEntity(id: _uuid.v4(), problemId: _problemId, stepOrder: _steps.length + 1);
    final res = await Navigator.of(context).push<ProblemStepEntity>(MaterialPageRoute(builder: (_) => StepEditorPage(stepOrder: _steps.length + 1, step: draft, imageStorage: widget.imageStorage)));
    if (res != null) setState(() => _steps.add(res));
  }

  Future<void> _editStep(int i) async {
    final res = await Navigator.of(context).push<ProblemStepEntity>(MaterialPageRoute(builder: (_) => StepEditorPage(stepOrder: i + 1, step: _steps[i], imageStorage: widget.imageStorage)));
    if (res != null) setState(() => _steps[i] = res);
  }

  Future<void> _addTag() async {
    final ctrl = TextEditingController();
    final val = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(title: const Text('إضافة وسم'), content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'مثال: TCP/IP')), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(AppStrings.cancel)), FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text(AppStrings.add))]));
    if (val != null && val.trim().isNotEmpty && !_tags.contains(val.trim())) setState(() => _tags.add(val.trim()));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    setState(() => _saving = true);
    final cat = context.read<ProblemsCubit>().state.categories.firstWhere((c) => c.id == _categoryId);
    final now = DateTime.now();
    final entity = ProblemEntity(id: _problemId, title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(), categoryId: cat.id, categoryName: cat.name, categoryColorHex: cat.colorHex, tags: _tags, stepsCount: _steps.length, steps: _steps, createdAt: widget.existing?.createdAt ?? now, updatedAt: now);
    final ok = await context.read<ProblemsCubit>().saveProblem(entity, isNew: widget.existing == null);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) { AppSnackBar.show(context, AppStrings.savedSuccess, type: SnackBarType.success); Navigator.of(context).pop(true); }
  }
}
