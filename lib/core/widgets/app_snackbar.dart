import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum SnackBarType { success, error, info }

abstract final class AppSnackBar {
  static void show(
    BuildContext context,
    String message, {
    SnackBarType type = SnackBarType.info,
  }) {
    final bg = switch (type) {
      SnackBarType.success => AppColors.success,
      SnackBarType.error => AppColors.errorLight,
      SnackBarType.info => AppColors.navy,
    };
    final icon = switch (type) {
      SnackBarType.success => Icons.check_circle_outline_rounded,
      SnackBarType.error => Icons.error_outline_rounded,
      SnackBarType.info => Icons.info_outline_rounded,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          margin: EdgeInsets.all(14.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.labelMd.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
