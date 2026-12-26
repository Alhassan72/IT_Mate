import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppCategoryChip extends StatelessWidget {
  const AppCategoryChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.onDelete,
    this.color,
    this.textColor,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = color ??
        (isSelected ? AppColors.navy : scheme.surface);
    final fg = textColor ??
        (isSelected ? Colors.white : scheme.onSurface);
    final r = BorderRadius.circular(999.r);

    return Material(
      color: bg,
      borderRadius: r,
      child: InkWell(
        onTap: onTap,
        borderRadius: r,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            borderRadius: r,
            border: isSelected
                ? null
                : Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMd.copyWith(
                  color: fg,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (onDelete != null) ...[
                SizedBox(width: 6.w),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.close_rounded, size: 15.sp, color: fg),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
