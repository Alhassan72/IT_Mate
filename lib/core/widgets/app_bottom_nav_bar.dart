import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = const [
      (icon: Icons.home_outlined, active: Icons.home_rounded, label: AppStrings.navHome),
      (icon: Icons.build_outlined, active: Icons.build_rounded, label: AppStrings.navProblems),
      (icon: Icons.devices_outlined, active: Icons.devices_rounded, label: AppStrings.navDevices),
      (icon: Icons.grid_view_outlined, active: Icons.grid_view_rounded, label: AppStrings.navMore),
    ];

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66.h,
          child: Row(
            children: List.generate(items.length, (i) {
              final selected = i == currentIndex;
              final color = selected
                  ? (Theme.of(context).brightness == Brightness.light
                      ? AppColors.navy
                      : AppColors.primaryDark)
                  : scheme.onSurfaceVariant;
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? items[i].active : items[i].icon,
                        size: 23.sp,
                        color: color,
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        items[i].label,
                        style: AppTextStyles.labelSm.copyWith(
                          color: color,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
