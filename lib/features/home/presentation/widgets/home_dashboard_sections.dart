import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/dashboard_cubit.dart';

class HomeStatsGrid extends StatelessWidget {
  const HomeStatsGrid({super.key, required this.state});
  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final items = [
      (AppStrings.totalProblems, state.problemsCount, Icons.build_outlined, AppColors.secondaryContainerLight, AppColors.blue),
      (AppStrings.totalDevices, state.devicesCount, Icons.devices_outlined, AppColors.surfaceLight, AppColors.navy),
      (AppStrings.totalNotes, state.notesCount, Icons.sticky_note_2_outlined, AppColors.warningContainer, AppColors.warning),
      (AppStrings.savedPasswords, state.passwordsCount, Icons.lock_outline_rounded, AppColors.successContainer, AppColors.success),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12.w,
      mainAxisSpacing: 12.h,
      childAspectRatio: 1.55,
      children: [
        for (final it in items)
          AppCard(
            padding: EdgeInsets.all(14.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    AppIconBox(icon: it.$3, backgroundColor: it.$4, iconColor: it.$5, size: 38, iconSize: 20, radius: 10),
                    const Spacer(),
                    AppText('${it.$2}', style: AppTextStyles.displayLg),
                  ],
                ),
                AppText(it.$1, style: AppTextStyles.labelMd, color: muted, maxLines: 1),
              ],
            ),
          ),
      ],
    );
  }
}

class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({
    super.key,
    required this.onAddProblem,
    required this.onAddDevice,
    required this.onAddPassword,
    required this.onAddNote,
  });

  final VoidCallback onAddProblem;
  final VoidCallback onAddDevice;
  final VoidCallback onAddPassword;
  final VoidCallback onAddNote;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: AppPrimaryButton(label: AppStrings.addProblem, icon: Icons.add_circle_outline_rounded, onPressed: onAddProblem)),
            SizedBox(width: 10.w),
            Expanded(child: AppPrimaryButton(label: AppStrings.addDevice, icon: Icons.devices_outlined, backgroundColor: AppColors.blue, onPressed: onAddDevice)),
          ],
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(child: _QuickChipCard(icon: Icons.key_rounded, label: AppStrings.addPassword, onTap: onAddPassword)),
            SizedBox(width: 10.w),
            Expanded(child: _QuickChipCard(icon: Icons.note_add_outlined, label: AppStrings.addNote, onTap: onAddNote)),
          ],
        ),
      ],
    );
  }
}

class _QuickChipCard extends StatelessWidget {
  const _QuickChipCard({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 10.w),
        radius: 12,
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18.sp, color: AppColors.blue),
            SizedBox(width: 6.w),
            AppText(label, style: AppTextStyles.labelLg, maxLines: 1),
          ],
        ),
      );
}
