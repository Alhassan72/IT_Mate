import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';

class DeviceIpHeroCard extends StatelessWidget {
  const DeviceIpHeroCard({
    super.key,
    required this.device,
    required this.clipboardService,
  });

  final DeviceEntity device;
  final ClipboardService clipboardService;

  @override
  Widget build(BuildContext context) {
    final hasIp = (device.ipAddress ?? '').isNotEmpty;
    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppBadge(
                label: device.type.labelAr,
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                textColor: Colors.white,
              ),
              const Spacer(),
              AppText('عنوان الشبكة (IP Address)', style: AppTextStyles.labelMd, color: Colors.white70),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              if (hasIp)
                AppCopyButton(
                  value: device.ipAddress!,
                  clipboardService: clipboardService,
                  label: AppStrings.copyIp,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                ),
              const Spacer(),
              AppMonoText(hasIp ? device.ipAddress! : 'غير مسجل', style: AppTextStyles.monoLg, color: Colors.white),
            ],
          ),
        ],
      ),
    );
  }
}

class DeviceDetailRowsCard extends StatelessWidget {
  const DeviceDetailRowsCard({super.key, required this.device});
  final DeviceEntity device;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final rows = device.type.isComputer
        ? [
            ('اسم الشخص المستخدم', device.userName ?? '-', false),
            ('القسم', device.department.isEmpty ? '-' : device.department, false),
            ('اسم المستخدم على الجهاز', device.windowsUsername ?? '-', true),
            ('اسم الماكينة', device.computerName ?? '-', true),
            ('نوع الجهاز / الموديل', device.deviceModel ?? '-', false),
          ]
        : [
            ('اسم الجهاز', device.deviceName ?? '-', false),
            ('نوع الجهاز', device.type.labelAr, false),
            ('القسم', device.department.isEmpty ? '-' : device.department, false),
          ];

    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: Row(
                children: [
                  AppText(rows[i].$1, style: AppTextStyles.labelMd, color: muted),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: rows[i].$3
                          ? AppMonoText(rows[i].$2, style: AppTextStyles.monoMd)
                          : AppText(rows[i].$2, style: AppTextStyles.labelLg, textAlign: TextAlign.end),
                    ),
                  ),
                ],
              ),
            ),
            if (i != rows.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}
