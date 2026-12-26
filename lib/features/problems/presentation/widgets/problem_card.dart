import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';

class ProblemCard extends StatelessWidget {
  const ProblemCard({super.key, required this.problem, required this.onTap});

  final ProblemEntity problem;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AppText(problem.title, style: AppTextStyles.titleMd, maxLines: 2)),
              SizedBox(width: 8.w),
              AppBadge(
                label: problem.categoryName,
                backgroundColor: problem.categoryTint,
                textColor: problem.categoryColor,
              ),
            ],
          ),
          SizedBox(height: 6.h),
          AppText(problem.description, style: AppTextStyles.bodyMd, color: muted, maxLines: 2),
          SizedBox(height: 12.h),
          const Divider(),
          SizedBox(height: 8.h),
          Row(
            children: [
              Icon(Icons.format_list_numbered_rounded, size: 15.sp, color: AppColors.blue),
              SizedBox(width: 4.w),
              AppText(
                '${problem.stepsCount} خطوات للحل',
                style: AppTextStyles.labelMd,
                color: AppColors.blue,
                fontWeight: FontWeight.w600,
              ),
              const Spacer(),
              AppText(DateFormatter.formatFull(problem.updatedAt), style: AppTextStyles.labelSm, color: muted),
            ],
          ),
        ],
      ),
    );
  }
}
