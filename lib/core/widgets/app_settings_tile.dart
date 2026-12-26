import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_box.dart';
import 'app_text.dart';

class AppSettingsTile extends StatelessWidget {
  const AppSettingsTile({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: AppIconBox(
        icon: icon,
        backgroundColor: iconBg,
        iconColor: iconColor,
        size: 36,
        iconSize: 19,
      ),
      title: AppText(title, style: AppTextStyles.labelLg),
      subtitle: subtitle != null
          ? AppText(subtitle!, style: AppTextStyles.labelSm, color: scheme.onSurfaceVariant)
          : null,
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_left_rounded) : null),
      onTap: onTap,
    );
  }
}
