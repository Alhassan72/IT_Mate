import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../home/presentation/cubit/dashboard_cubit.dart';
import '../widgets/more_menu_card.dart';

class MorePage extends StatelessWidget {
  const MorePage({
    super.key,
    required this.onOpenPasswords,
    required this.onOpenNotes,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenPasswords;
  final VoidCallback onOpenNotes;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppHeader(title: AppStrings.moreTitle, subtitle: AppStrings.moreSubtitle),
                SizedBox(height: 20.h),
                MoreMenuCard(
                  icon: Icons.lock_outline_rounded,
                  tint: AppColors.successContainer,
                  iconColor: AppColors.success,
                  title: AppStrings.passwords,
                  subtitle: 'خزنة مشفرة ومحمية بكلمة مرور رئيسية (${state.passwordsCount} حساباً)',
                  onTap: onOpenPasswords,
                ),
                SizedBox(height: 12.h),
                MoreMenuCard(
                  icon: Icons.sticky_note_2_outlined,
                  tint: AppColors.warningContainer,
                  iconColor: AppColors.warning,
                  title: AppStrings.notes,
                  subtitle: 'ملاحظات العمل السريعة والتعليمات اليومية (${state.notesCount} ملاحظة)',
                  onTap: onOpenNotes,
                ),
                SizedBox(height: 12.h),
                MoreMenuCard(
                  icon: Icons.settings_outlined,
                  tint: AppColors.secondaryContainerLight,
                  iconColor: AppColors.blue,
                  title: AppStrings.settings,
                  subtitle: 'المظهر، الأمان، النسخ الاحتياطي، والتصنيفات',
                  onTap: onOpenSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
