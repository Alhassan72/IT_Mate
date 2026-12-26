import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_text_styles.dart';

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.onFilterTap,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = BorderRadius.circular(14.r);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 46.h,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: r,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppTextStyles.bodyMd.copyWith(color: scheme.onSurface),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.bodyMd.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: scheme.onSurfaceVariant,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
            ),
          ),
        ),
        if (onFilterTap != null) ...[
          SizedBox(width: 8.w),
          Material(
            color: scheme.surface,
            borderRadius: r,
            child: InkWell(
              onTap: onFilterTap,
              borderRadius: r,
              child: Container(
                width: 46.h,
                height: 46.h,
                decoration: BoxDecoration(
                  borderRadius: r,
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  size: 20.sp,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
