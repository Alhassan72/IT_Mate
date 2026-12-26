import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';

class MoreMenuCard extends StatelessWidget {
  const MoreMenuCard({
    super.key,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          AppIconBox(icon: icon, backgroundColor: tint, iconColor: iconColor, size: 50, iconSize: 24, radius: 14),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(title, style: AppTextStyles.titleMd, maxLines: 1),
                SizedBox(height: 3.h),
                AppText(subtitle, style: AppTextStyles.labelMd, color: muted, maxLines: 2),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, size: 22.sp, color: muted),
        ],
      ),
    );
  }
}
