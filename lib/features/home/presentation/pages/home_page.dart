import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/home_activity_section.dart';
import '../widgets/home_dashboard_sections.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onOpenSettings,
    required this.onAddProblem,
    required this.onAddDevice,
    required this.onAddPassword,
    required this.onAddNote,
    required this.onOpenProblemsTab,
    required this.onOpenProblemDetails,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onAddProblem;
  final VoidCallback onAddDevice;
  final VoidCallback onAddPassword;
  final VoidCallback onAddNote;
  final VoidCallback onOpenProblemsTab;
  final ValueChanged<String> onOpenProblemDetails;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) => RefreshIndicator(
            onRefresh: () => context.read<DashboardCubit>().refresh(),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              children: [
                AppHeader(
                  eyebrow: AppStrings.appTagline,
                  title: AppStrings.welcomeTitle,
                  subtitle: AppStrings.welcomeSubtitle,
                  trailing: AppCard(
                    padding: EdgeInsets.all(10.w),
                    radius: 12,
                    onTap: onOpenSettings,
                    child: Icon(Icons.settings_outlined, size: 22.sp),
                  ),
                ),
                SizedBox(height: 18.h),
                HomeStatsGrid(state: state),
                SizedBox(height: 22.h),
                const AppSectionHeader(title: AppStrings.quickActions),
                SizedBox(height: 10.h),
                HomeQuickActions(
                  onAddProblem: onAddProblem,
                  onAddDevice: onAddDevice,
                  onAddPassword: onAddPassword,
                  onAddNote: onAddNote,
                ),
                SizedBox(height: 22.h),
                AppSectionHeader(
                  title: AppStrings.recentlyUsed,
                  trailingLabel: AppStrings.viewAll,
                  onTrailingTap: onOpenProblemsTab,
                ),
                SizedBox(height: 10.h),
                HomeRecentSection(problems: state.recentProblems, onOpenProblem: onOpenProblemDetails),
                SizedBox(height: 12.h),
                const AppSectionHeader(title: AppStrings.recentActivity),
                SizedBox(height: 10.h),
                HomeActivityCard(activities: state.activities),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
