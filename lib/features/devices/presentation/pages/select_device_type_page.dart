import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';
import '../cubit/devices_cubit.dart';
import 'device_form_page.dart';

class SelectDeviceTypePage extends StatelessWidget {
  const SelectDeviceTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: const AppBackAppBar(title: 'إضافة جهاز جديد'),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اختر نوع الجهاز',
              style: AppTextStyles.headlineLg.copyWith(color: scheme.onSurface),
            ),
            SizedBox(height: 6.h),
            Text(
              'سيتم عرض الحقول المناسبة تلقائياً بناءً على نوع الجهاز المختار.',
              style: AppTextStyles.bodyMd.copyWith(color: scheme.onSurfaceVariant),
            ),
            SizedBox(height: 20.h),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 0.96,
              children: [
                for (final type in DeviceType.values)
                  AppCard(
                    onTap: () => _openForm(context, type),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIconBox(
                          icon: type.icon,
                          backgroundColor: type.tintColor,
                          iconColor: type.iconColor,
                          size: 56,
                          iconSize: 28,
                          radius: 16,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          type.labelAr,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.titleMd.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          type.cardHint,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: AppTextStyles.labelSm.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, DeviceType type) async {
    final cubit = context.read<DevicesCubit>();
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: DeviceFormPage(type: type),
        ),
      ),
    );
    if (saved == true && context.mounted) Navigator.of(context).pop(true);
  }
}
