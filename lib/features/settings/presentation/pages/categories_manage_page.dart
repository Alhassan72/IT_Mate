import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../problems/domain/entities/problem_entities.dart';
import '../../../problems/presentation/cubit/problems_cubit.dart';
import '../../../problems/presentation/cubit/problems_state.dart';

class CategoriesManagePage extends StatelessWidget {
  const CategoriesManagePage({super.key});

  static const _colorOptions = ['16A34A', 'EA580C', '0284C7', 'D97706', '7C3AED', '2563EB', '1E40AF', '64748B'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBackAppBar(title: AppStrings.manageCategories),
      floatingActionButton: AppFab(onPressed: () => _openDialog(context)),
      body: BlocBuilder<ProblemsCubit, ProblemsState>(
        builder: (context, state) {
          return ListView.separated(
            padding: EdgeInsets.all(16.w),
            itemCount: state.categories.length,
            separatorBuilder: (_, _) => SizedBox(height: 10.h),
            itemBuilder: (_, i) {
              final c = state.categories[i];
              return AppCard(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                child: Row(
                  children: [
                    Container(
                      width: 14.w,
                      height: 14.w,
                      decoration: BoxDecoration(color: c.color, shape: BoxShape.circle),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(child: Text(c.name, style: AppTextStyles.titleMd)),
                    if (!c.isDefault)
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.errorLight),
                        onPressed: () => _delete(context, c),
                      )
                    else
                      const AppBadge(
                        label: 'افتراضي',
                        backgroundColor: AppColors.surfaceLight,
                        textColor: AppColors.textSecondaryLight,
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    String selectedColor = _colorOptions.first;
    final cubit = context.read<ProblemsCubit>();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('إضافة تصنيف جديد'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'اسم التصنيف')),
              SizedBox(height: 14.h),
              Wrap(
                spacing: 8.w,
                children: [
                  for (final hex in _colorOptions)
                    GestureDetector(
                      onTap: () => setState(() => selectedColor = hex),
                      child: Container(
                        width: 26.w,
                        height: 26.w,
                        decoration: BoxDecoration(
                          color: AppColors.fromHex(hex),
                          shape: BoxShape.circle,
                          border: Border.all(color: selectedColor == hex ? Colors.black : Colors.transparent, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(AppStrings.cancel)),
            FilledButton(
              onPressed: () async {
                if (ctrl.text.trim().isEmpty) return;
                final err = await cubit.saveCategory(
                  ProblemCategoryEntity(id: const Uuid().v4(), name: ctrl.text.trim(), colorHex: selectedColor),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (err != null && context.mounted) {
                  AppSnackBar.show(context, err, type: SnackBarType.error);
                }
              },
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, ProblemCategoryEntity c) async {
    final ok = await AppConfirmDialog.show(context, title: AppStrings.confirmDeleteTitle, message: 'حذف التصنيف "${c.name}"؟');
    if (!ok || !context.mounted) return;
    final err = await context.read<ProblemsCubit>().deleteCategory(c.id);
    if (err != null && context.mounted) {
      AppSnackBar.show(context, err, type: SnackBarType.error);
    }
  }
}
