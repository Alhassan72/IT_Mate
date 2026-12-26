import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';
import '../cubit/problems_cubit.dart';
import '../widgets/problem_details_widgets.dart';
import 'problem_form_page.dart';

class ProblemDetailsPage extends StatefulWidget {
  const ProblemDetailsPage({
    super.key,
    required this.problem,
    required this.imageStorage,
    required this.clipboardService,
  });

  final ProblemEntity problem;
  final ImageStorageService imageStorage;
  final ClipboardService clipboardService;

  @override
  State<ProblemDetailsPage> createState() => _ProblemDetailsPageState();
}

class _ProblemDetailsPageState extends State<ProblemDetailsPage> {
  late ProblemEntity _current = widget.problem;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBackAppBar(
        title: 'تفاصيل المشكلة',
        actions: [
          IconButton(icon: Icon(Icons.copy_rounded, size: 20.sp), onPressed: _copyAll),
          IconButton(icon: Icon(Icons.edit_outlined, size: 21.sp), onPressed: _edit),
        ],
      ),
      bottomNavigationBar: AppStickyBottomBar(
        child: Row(
          children: [
            Expanded(child: AppActionButton(label: AppStrings.edit, icon: Icons.edit_outlined, backgroundColor: AppColors.secondaryContainerLight, foregroundColor: AppColors.secondaryLight, height: 44, onTap: _edit)),
            SizedBox(width: 8.w),
            Expanded(child: AppActionButton(label: AppStrings.copy, icon: Icons.copy_rounded, backgroundColor: scheme.surfaceContainerHighest.withValues(alpha: 0.4), foregroundColor: scheme.onSurface, height: 44, onTap: _copyAll)),
            SizedBox(width: 8.w),
            Expanded(child: AppActionButton(label: AppStrings.delete, icon: Icons.delete_outline_rounded, backgroundColor: AppColors.errorContainerLight, foregroundColor: AppColors.errorLight, height: 44, onTap: _delete)),
          ],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          ProblemSummaryCard(problem: _current, formattedDate: DateFormatter.formatFull(_current.updatedAt)),
          SizedBox(height: 18.h),
          AppSectionHeader(title: 'خطوات الحل (${_current.steps.length} خطوات)'),
          SizedBox(height: 10.h),
          for (int i = 0; i < _current.steps.length; i++) ...[
            ProblemDetailStepCard(step: _current.steps[i], order: i + 1),
            SizedBox(height: 12.h),
          ],
        ],
      ),
    );
  }

  Future<void> _copyAll() async {
    final buf = StringBuffer()..writeln(_current.title)..writeln(_current.description)..writeln();
    for (int i = 0; i < _current.steps.length; i++) {
      final s = _current.steps[i];
      buf.writeln('${i + 1}. ${s.title ?? ''}');
      if (s.description.isNotEmpty) buf.writeln(s.description);
    }
    await widget.clipboardService.copyText(buf.toString());
    if (mounted) AppSnackBar.show(context, 'تم نسخ تفاصيل المشكلة والخطوات', type: SnackBarType.success);
  }

  Future<void> _edit() async {
    final cubit = context.read<ProblemsCubit>();
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => BlocProvider.value(value: cubit, child: ProblemFormPage(imageStorage: widget.imageStorage, existing: _current))),
    );
    if (updated == true) {
      final fresh = await cubit.getDetails(_current.id);
      if (fresh != null && mounted) setState(() => _current = fresh);
    }
  }

  Future<void> _delete() async {
    final ok = await AppConfirmDialog.show(context, title: AppStrings.confirmDeleteTitle, message: 'هل تريد حذف المشكلة "${_current.title}" وجميع خطواتها وصورها؟');
    if (!ok || !mounted) return;
    final deleted = await context.read<ProblemsCubit>().deleteProblem(_current.id);
    if (deleted && mounted) {
      AppSnackBar.show(context, AppStrings.deletedSuccess, type: SnackBarType.success);
      Navigator.of(context).pop();
    }
  }
}
