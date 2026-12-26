import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/security/vault_crypto_service.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../problems/presentation/cubit/problems_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/settings_dialogs.dart';
import 'categories_manage_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.backupService,
    required this.cryptoService,
    required this.onRestoreCompleted,
  });

  final BackupService backupService;
  final VaultCryptoService cryptoService;
  final VoidCallback onRestoreCompleted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const AppBackAppBar(title: AppStrings.settings),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();
          return ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              _section(context, AppStrings.appearance, [
                AppSettingsTile(
                  icon: Icons.palette_outlined,
                  iconBg: AppColors.secondaryContainerLight,
                  iconColor: AppColors.blue,
                  title: AppStrings.appearance,
                  trailing: AppText(state.isDark ? AppStrings.darkMode : AppStrings.lightMode, style: AppTextStyles.labelMd, color: AppColors.blue),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: AppIconBox(icon: Icons.dark_mode_outlined, backgroundColor: AppColors.surfaceLight, iconColor: scheme.onSurface, size: 36, iconSize: 19),
                  title: AppText(AppStrings.darkMode, style: AppTextStyles.labelLg),
                  value: state.isDark,
                  onChanged: cubit.toggleDarkMode,
                ),
              ]),
              _section(context, AppStrings.securitySettings, [
                AppSettingsTile(
                  icon: Icons.shield_outlined,
                  iconBg: AppColors.secondaryContainerLight,
                  iconColor: AppColors.blue,
                  title: AppStrings.autoLock,
                  subtitle: state.autoLockMinutes > 0 ? 'بعد ${state.autoLockMinutes} دقائق' : 'عند إغلاق التطبيق',
                  onTap: () => _pickAutoLock(context, cubit, state.autoLockMinutes),
                ),
                AppSettingsTile(
                  icon: Icons.password_rounded,
                  iconBg: AppColors.secondaryContainerLight,
                  iconColor: AppColors.navy,
                  title: AppStrings.changeMasterPassword,
                  onTap: () => SettingsDialogs.changeMasterPassword(context, cryptoService),
                ),
              ]),
              _section(context, AppStrings.dataOrganization, [
                AppSettingsTile(
                  icon: Icons.backup_outlined,
                  iconBg: AppColors.successContainer,
                  iconColor: AppColors.success,
                  title: AppStrings.backupRestore,
                  onTap: () => SettingsDialogs.showBackupSheet(context, backupService, onRestoreCompleted),
                ),
                AppSettingsTile(
                  icon: Icons.category_outlined,
                  iconBg: AppColors.warningContainer,
                  iconColor: AppColors.warning,
                  title: AppStrings.manageCategories,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => BlocProvider.value(value: context.read<ProblemsCubit>(), child: const CategoriesManagePage()),
                  )),
                ),
              ]),
              _section(context, 'التطبيق', [
                AppSettingsTile(
                  icon: Icons.info_outline_rounded,
                  iconBg: AppColors.surfaceLight,
                  iconColor: scheme.onSurface,
                  title: AppStrings.aboutApp,
                  subtitle: AppConstants.appName,
                  trailing: AppText(AppConstants.appVersion, style: AppTextStyles.labelMd, color: scheme.onSurfaceVariant),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> tiles) => Padding(
        padding: EdgeInsets.only(bottom: 18.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 8.h, right: 4.w),
              child: AppText(title, style: AppTextStyles.labelLg, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            AppCard(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
              child: Column(
                children: [
                  for (int i = 0; i < tiles.length; i++) ...[
                    tiles[i],
                    if (i != tiles.length - 1) const Divider(),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Future<void> _pickAutoLock(BuildContext context, SettingsCubit cubit, int current) async {
    final chosen = await AppSortSheet.show<int>(
      context,
      current: current,
      options: [
        for (final m in AppConstants.autoLockOptions)
          SortOption(value: m, label: m == 0 ? 'عند إغلاق التطبيق' : 'بعد $m دقائق'),
      ],
    );
    if (chosen != null) await cubit.setAutoLockMinutes(chosen);
  }
}
