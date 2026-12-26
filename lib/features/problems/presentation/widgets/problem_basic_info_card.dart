import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/problems_cubit.dart';

class ProblemBasicInfoCard extends StatelessWidget {
  const ProblemBasicInfoCard({
    super.key,
    required this.titleCtrl,
    required this.descCtrl,
    required this.categoryId,
    required this.tags,
    required this.onCategoryChanged,
    required this.onAddTag,
    required this.onRemoveTag,
  });

  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final String? categoryId;
  final List<String> tags;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onAddTag;
  final ValueChanged<String> onRemoveTag;

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<ProblemsCubit>().state.categories;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(label: 'عنوان المشكلة', controller: titleCtrl, hint: 'مثال: توقف طابعة HP عن الاستجابة عبر الشبكة', validator: (v) => Validators.required(v, label: 'عنوان المشكلة')),
          SizedBox(height: 14.h),
          AppText('التصنيف', style: AppTextStyles.labelLg),
          SizedBox(height: 6.h),
          DropdownButtonFormField<String>(
            initialValue: categoryId,
            decoration: InputDecoration(filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r))),
            items: cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
            onChanged: onCategoryChanged,
          ),
          SizedBox(height: 14.h),
          AppTextField(label: 'وصف المشكلة', controller: descCtrl, hint: 'اكتب وصفاً مختصراً للمشكلة وأعراضها...', minLines: 3, maxLines: 6, validator: (v) => Validators.required(v, label: 'وصف المشكلة')),
          SizedBox(height: 14.h),
          AppText('كلمات مفتاحية', style: AppTextStyles.labelLg),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final t in tags)
                AppCategoryChip(
                  label: t,
                  color: AppColors.secondaryContainerLight,
                  textColor: AppColors.secondaryLight,
                  onDelete: () => onRemoveTag(t),
                ),
              AppCategoryChip(label: '+ إضافة وسم', onTap: onAddTag),
            ],
          ),
        ],
      ),
    );
  }
}
