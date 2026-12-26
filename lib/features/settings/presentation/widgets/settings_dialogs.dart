import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/security/vault_crypto_service.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';

abstract final class SettingsDialogs {
  static Future<void> changeMasterPassword(BuildContext context, VaultCryptoService crypto) async {
    if (!await crypto.hasMasterPassword()) {
      if (context.mounted) AppSnackBar.show(context, 'يرجى إعداد كلمة مرور الخزنة أولاً من قسم كلمات المرور');
      return;
    }
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.changeMasterPassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: oldCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور الحالية')),
            SizedBox(height: 10.h),
            TextField(controller: newCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(AppStrings.cancel)),
          FilledButton(
            onPressed: () async {
              final err = Validators.masterPassword(newCtrl.text);
              if (err != null) {
                AppSnackBar.show(context, err, type: SnackBarType.error);
                return;
              }
              final ok = await crypto.changeMasterPassword(oldCtrl.text, newCtrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                AppSnackBar.show(context, ok ? 'تم تغيير كلمة المرور بنجاح' : 'كلمة المرور الحالية غير صحيحة', type: ok ? SnackBarType.success : SnackBarType.error);
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }

  static Future<void> showBackupSheet(BuildContext context, BackupService service, VoidCallback onRestored) {
    return showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppPrimaryButton(
                label: 'إنشاء نسخة احتياطية مشفّرة',
                icon: Icons.upload_file_rounded,
                onPressed: () {
                  Navigator.pop(ctx);
                  _createBackup(context, service);
                },
              ),
              SizedBox(height: 10.h),
              AppActionButton(
                label: 'استعادة من نسخة احتياطية',
                icon: Icons.download_rounded,
                backgroundColor: AppColors.secondaryContainerLight,
                foregroundColor: AppColors.navy,
                height: 48,
                onTap: () {
                  Navigator.pop(ctx);
                  _restoreBackup(context, service, onRestored);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _createBackup(BuildContext context, BackupService service) async {
    final pwd = await _askPassword(context, 'كلمة مرور تشفير النسخة الاحتياطية');
    if (pwd == null || pwd.length < 4 || !context.mounted) return;
    try {
      final file = await service.createEncryptedBackup(pwd);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'IT Mate Encrypted Backup'));
    } catch (e) {
      if (context.mounted) AppSnackBar.show(context, '$e', type: SnackBarType.error);
    }
  }

  static Future<void> _restoreBackup(BuildContext context, BackupService service, VoidCallback onRestored) async {
    final confirmed = await AppConfirmDialog.show(context, title: 'تحذير الاستعادة', message: 'استعادة النسخة ستستبدل البيانات الحالية بالكامل. هل تريد المتابعة؟', confirmLabel: AppStrings.confirm);
    if (!confirmed || !context.mounted) return;
    final picked = await FilePicker.platform.pickFiles();
    if (picked == null || picked.files.single.path == null || !context.mounted) return;
    final pwd = await _askPassword(context, 'أدخل كلمة مرور النسخة الاحتياطية');
    if (pwd == null || !context.mounted) return;
    try {
      await service.restoreEncryptedBackup(File(picked.files.single.path!), pwd);
      onRestored();
      if (context.mounted) AppSnackBar.show(context, 'تمت استعادة البيانات بنجاح', type: SnackBarType.success);
    } catch (e) {
      if (context.mounted) AppSnackBar.show(context, '$e', type: SnackBarType.error);
    }
  }

  static Future<String?> _askPassword(BuildContext context, String title) => showDialog<String>(
        context: context,
        builder: (ctx) {
          final ctrl = TextEditingController();
          return AlertDialog(
            title: Text(title),
            content: TextField(controller: ctrl, obscureText: true, autofocus: true, decoration: const InputDecoration(hintText: '••••••••')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(AppStrings.cancel)),
              FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text(AppStrings.confirm)),
            ],
          );
        },
      );
}
