import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';

class DeviceCard extends StatelessWidget {
  const DeviceCard({
    super.key,
    required this.device,
    required this.clipboardService,
    required this.onTap,
  });

  final DeviceEntity device;
  final ClipboardService clipboardService;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final hasIp = (device.ipAddress ?? '').isNotEmpty;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(14.w),
      child: Column(
        children: [
          Row(
            children: [
              AppIconBox(
                icon: device.type.icon,
                backgroundColor: device.type.tintColor,
                iconColor: device.type.iconColor,
                size: 46,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(device.displayTitle, style: AppTextStyles.titleMd, maxLines: 1),
                    SizedBox(height: 2.h),
                    AppText(
                      device.department.isNotEmpty
                          ? '${device.type.shortLabelAr} • ${device.department}'
                          : device.type.shortLabelAr,
                      style: AppTextStyles.labelMd,
                      color: muted,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, size: 20.sp, color: muted),
            ],
          ),
          if (hasIp) ...[
            SizedBox(height: 12.h),
            const Divider(),
            SizedBox(height: 10.h),
            Row(
              children: [
                AppMonoText(
                  device.ipAddress!,
                  style: AppTextStyles.monoMd.copyWith(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                AppCopyButton(
                  value: device.ipAddress!,
                  clipboardService: clipboardService,
                  label: AppStrings.copyIp,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
