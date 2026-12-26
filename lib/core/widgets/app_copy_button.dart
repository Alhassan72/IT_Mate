import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../security/clipboard_service.dart';
import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_snackbar.dart';

class AppCopyButton extends StatelessWidget {
  const AppCopyButton({
    super.key,
    required this.value,
    required this.clipboardService,
    this.label = AppStrings.copy,
    this.isSensitive = false,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String value;
  final ClipboardService clipboardService;
  final String label;
  final bool isSensitive;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.secondaryContainerLight;
    final fg = foregroundColor ?? AppColors.secondaryLight;
    final r = BorderRadius.circular(10.r);

    return Material(
      color: bg,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: () async {
          await clipboardService.copyText(value, isSensitive: isSensitive);
          if (context.mounted) {
            AppSnackBar.show(
              context,
              isSensitive ? AppStrings.copiedSensitive : AppStrings.copied,
              type: SnackBarType.success,
            );
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.copy_rounded, size: 15.sp, color: fg),
              SizedBox(width: 4.w),
              Text(
                label,
                style: AppTextStyles.labelSm.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
