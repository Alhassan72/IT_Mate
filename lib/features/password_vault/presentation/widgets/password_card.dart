import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/password_entity.dart';

class PasswordCard extends StatefulWidget {
  const PasswordCard({
    super.key,
    required this.entry,
    required this.clipboardService,
    required this.onEdit,
    required this.onDelete,
  });

  final PasswordEntity entry;
  final ClipboardService clipboardService;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final boxColor = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFF3F5F8)
        : const Color(0xFF273549);

    return AppCard(
      padding: EdgeInsets.all(14.w),
      child: Column(
        children: [
          Row(
            children: [
              const AppIconBox(
                icon: Icons.vpn_key_outlined,
                backgroundColor: AppColors.secondaryContainerLight,
                iconColor: AppColors.blue,
                size: 40,
                iconSize: 20,
              ),
              SizedBox(width: 10.w),
              Expanded(child: AppText(widget.entry.serviceName, style: AppTextStyles.titleMd, maxLines: 1)),
              IconButton(icon: Icon(Icons.edit_outlined, size: 20.sp, color: muted), onPressed: widget.onEdit, visualDensity: VisualDensity.compact),
              IconButton(icon: Icon(Icons.delete_outline_rounded, size: 20.sp, color: AppColors.errorLight), onPressed: widget.onDelete, visualDensity: VisualDensity.compact),
            ],
          ),
          SizedBox(height: 10.h),
          _CredentialRow(
            label: 'اسم المستخدم',
            value: widget.entry.username,
            boxColor: boxColor,
            trailing: AppCopyButton(value: widget.entry.username, clipboardService: widget.clipboardService, label: AppStrings.copy),
          ),
          SizedBox(height: 8.h),
          _CredentialRow(
            label: 'كلمة المرور',
            value: _visible ? widget.entry.password : '••••••••••••',
            boxColor: boxColor,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(_visible ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18.sp, color: muted),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _visible = !_visible),
                ),
                AppCopyButton(value: widget.entry.password, clipboardService: widget.clipboardService, label: AppStrings.copy, isSensitive: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CredentialRow extends StatelessWidget {
  const _CredentialRow({required this.label, required this.value, required this.boxColor, required this.trailing});
  final String label;
  final String value;
  final Color boxColor;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(color: boxColor, borderRadius: BorderRadius.circular(12.r)),
      child: Row(
        children: [
          trailing,
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppText(label, style: AppTextStyles.labelSm, color: muted),
                AppMonoText(value, style: AppTextStyles.monoMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
