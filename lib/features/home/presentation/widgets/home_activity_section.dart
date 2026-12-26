import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/dashboard_cubit.dart';

class HomeRecentSection extends StatelessWidget {
  const HomeRecentSection({
    super.key,
    required this.problems,
    required this.onOpenProblem,
  });

  final List<RecentProblemItem> problems;
  final ValueChanged<String> onOpenProblem;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    if (problems.isEmpty) {
      return AppCard(child: AppText('لا توجد مشكلات مستخدمة مؤخراً بعد.', color: muted));
    }
    return Column(
      children: [
        for (final p in problems) ...[
          AppCard(
            onTap: () => onOpenProblem(p.id),
            child: Row(
              children: [
                const AppIconBox(
                  icon: Icons.build_outlined,
                  backgroundColor: AppColors.secondaryContainerLight,
                  iconColor: AppColors.blue,
                  size: 42,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(p.title, style: AppTextStyles.labelLg, maxLines: 2),
                      SizedBox(height: 2.h),
                      AppText('${p.stepsCount} خطوات • ${p.categoryName}', style: AppTextStyles.labelSm, color: muted),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded),
              ],
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ],
    );
  }
}

class HomeActivityCard extends StatelessWidget {
  const HomeActivityCard({super.key, required this.activities});
  final List<RecentActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    if (activities.isEmpty) {
      return AppCard(
        child: AppText('سيظهر هنا آخر النشاطات عند إضافة أو تعديل السجلات.', color: muted),
      );
    }
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Column(
        children: [
          for (int i = 0; i < activities.length; i++) ...[
            _ActivityTile(item: activities[i]),
            if (i != activities.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item});
  final RecentActivityItem item;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final dotColor = switch (item.entityType) {
      'problem' => AppColors.blue,
      'device' => AppColors.success,
      'note' => AppColors.warning,
      _ => AppColors.navy,
    };
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Container(width: 8.w, height: 8.w, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(item.title, style: AppTextStyles.labelMd, fontWeight: FontWeight.w600, maxLines: 2),
                if (item.subtitle.isNotEmpty)
                  AppText(item.subtitle, style: AppTextStyles.labelSm, color: muted),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          AppText(DateFormatter.formatRelative(item.createdAt), style: AppTextStyles.labelSm, color: muted),
        ],
      ),
    );
  }
}
