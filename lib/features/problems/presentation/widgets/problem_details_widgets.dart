import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';
import '../pages/full_screen_image_viewer.dart';

class ProblemDetailStepCard extends StatelessWidget {
  const ProblemDetailStepCard({
    super.key,
    required this.step,
    required this.order,
  });

  final ProblemStepEntity step;
  final int order;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppStepBadge(number: order),
              SizedBox(width: 8.w),
              Expanded(child: AppText(step.title ?? 'الخطوة $order', style: AppTextStyles.titleMd, maxLines: 1)),
            ],
          ),
          if (step.description.isNotEmpty) ...[
            SizedBox(height: 8.h),
            AppText(step.description, style: AppTextStyles.bodyMd, color: muted),
          ],
          for (final im in step.images) ...[
            SizedBox(height: 10.h),
            GestureDetector(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => FullScreenImageViewer(imagePath: im.displayPath)),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: File(im.displayPath).existsSync()
                        ? Image.file(File(im.displayPath), width: double.infinity, height: 180.h, fit: BoxFit.cover)
                        : Container(height: 100.h, color: Colors.black12, child: const Center(child: Text('الصورة غير موجودة'))),
                  ),
                  PositionedDirectional(
                    bottom: 8.h,
                    end: 8.w,
                    child: const AppBadge(
                      label: 'اضغط للتكبير',
                      icon: Icons.zoom_in_rounded,
                      backgroundColor: AppColors.navy,
                      textColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if ((step.notes ?? '').isNotEmpty) ...[
            SizedBox(height: 10.h),
            AppInfoBanner(
              text: 'ملاحظة: ${step.notes!}',
              icon: Icons.info_outline_rounded,
              backgroundColor: AppColors.warningContainer,
              foregroundColor: AppColors.onWarningContainer,
            ),
          ],
        ],
      ),
    );
  }
}

class ProblemSummaryCard extends StatelessWidget {
  const ProblemSummaryCard({super.key, required this.problem, required this.formattedDate});
  final ProblemEntity problem;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppBadge(label: problem.categoryName, backgroundColor: problem.categoryTint, textColor: problem.categoryColor),
              const Spacer(),
              AppText(formattedDate, style: AppTextStyles.labelSm, color: muted),
            ],
          ),
          SizedBox(height: 10.h),
          AppText(problem.title, style: AppTextStyles.headlineMd),
          SizedBox(height: 8.h),
          AppText(problem.description, style: AppTextStyles.bodyMd, color: muted),
          if (problem.tags.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: problem.tags
                  .map((t) => AppBadge(label: '#$t', backgroundColor: AppColors.surfaceLight, textColor: AppColors.textSecondaryLight))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
