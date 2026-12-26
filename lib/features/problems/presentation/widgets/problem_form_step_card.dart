import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';

class ProblemFormStepCard extends StatelessWidget {
  const ProblemFormStepCard({
    super.key,
    required this.index,
    required this.step,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final ProblemStepEntity step;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppStepBadge(number: index + 1),
              SizedBox(width: 8.w),
              Expanded(child: AppText(step.title ?? 'الخطوة ${index + 1}', style: AppTextStyles.titleMd, maxLines: 1)),
              const Icon(Icons.drag_indicator_rounded, color: Colors.grey),
              IconButton(icon: const Icon(Icons.delete_outline_rounded, color: AppColors.errorLight), onPressed: onDelete),
            ],
          ),
          if (step.description.isNotEmpty) ...[
            SizedBox(height: 6.h),
            AppText(step.description, style: AppTextStyles.bodyMd, maxLines: 2),
          ],
          SizedBox(height: 10.h),
          AppActionButton(
            label: 'تعديل (${step.images.length} صور)',
            icon: Icons.edit_outlined,
            backgroundColor: AppColors.secondaryContainerLight,
            foregroundColor: AppColors.secondaryLight,
            height: 36,
            onTap: onEdit,
          ),
        ],
      ),
    );
  }
}
