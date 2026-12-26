import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/password_entity.dart';
import '../cubit/password_vault_cubit.dart';
import '../cubit/password_vault_state.dart';
import 'password_card.dart';

class VaultUnlockedBody extends StatelessWidget {
  const VaultUnlockedBody({
    super.key,
    required this.state,
    required this.clipboardService,
    required this.onEdit,
    required this.onAdd,
  });

  final PasswordVaultState state;
  final ClipboardService clipboardService;
  final ValueChanged<PasswordEntity> onEdit;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          SizedBox(height: 8.h),
          AppSearchBar(
            hint: 'ابحث باسم الخدمة أو اسم المستخدم...',
            onChanged: (q) => context.read<PasswordVaultCubit>().loadPasswords(query: q),
          ),
          SizedBox(height: 14.h),
          Expanded(
            child: state.passwords.isEmpty
                ? AppEmptyState(
                    icon: Icons.vpn_key_outlined,
                    title: 'الخزنة فارغة',
                    subtitle: 'أضف كلمات مرور الأنظمة والخوادم بأمان وتشفير كامل.',
                    actionLabel: AppStrings.addPassword,
                    onAction: onAdd,
                  )
                : ListView.separated(
                    padding: EdgeInsets.only(bottom: 24.h),
                    itemCount: state.passwords.length,
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (_, i) {
                      final entry = state.passwords[i];
                      return PasswordCard(
                        entry: entry,
                        clipboardService: clipboardService,
                        onEdit: () => onEdit(entry),
                        onDelete: () => _delete(context, entry),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, PasswordEntity entry) async {
    final ok = await AppConfirmDialog.show(context, title: AppStrings.confirmDeleteTitle, message: 'هل تريد حذف بيانات "${entry.serviceName}" نهائياً؟');
    if (!ok || !context.mounted) return;
    final deleted = await context.read<PasswordVaultCubit>().deletePassword(entry.id);
    if (deleted && context.mounted) AppSnackBar.show(context, AppStrings.deletedSuccess, type: SnackBarType.success);
  }
}
