import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';
import '../cubit/devices_cubit.dart';
import '../cubit/devices_state.dart';
import 'device_card.dart';

class DevicesFilterChips extends StatelessWidget {
  const DevicesFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DevicesCubit, DevicesState>(
      buildWhen: (p, c) => p.filterType != c.filterType,
      builder: (context, state) {
        final cubit = context.read<DevicesCubit>();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppCategoryChip(
                label: AppStrings.all,
                isSelected: state.filterType == null,
                onTap: () => cubit.loadDevices(clearFilter: true),
              ),
              for (final type in DeviceType.values) ...[
                SizedBox(width: 8.w),
                AppCategoryChip(
                  label: type.shortLabelAr,
                  isSelected: state.filterType == type,
                  onTap: () => cubit.loadDevices(filterType: type),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class DevicesListBody extends StatelessWidget {
  const DevicesListBody({
    super.key,
    required this.clipboardService,
    required this.onAdd,
    required this.onOpenDetails,
  });

  final ClipboardService clipboardService;
  final VoidCallback onAdd;
  final ValueChanged<DeviceEntity> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DevicesCubit, DevicesState>(
      builder: (context, state) {
        if (state.status == DevicesStatus.loading) return const AppLoadingState();
        if (state.status == DevicesStatus.error) {
          return AppErrorState(
            message: state.errorMessage ?? 'حدث خطأ',
            onRetry: () => context.read<DevicesCubit>().loadDevices(),
          );
        }
        if (state.devices.isEmpty) {
          return AppEmptyState(
            icon: Icons.devices_outlined,
            title: 'لا توجد أجهزة مسجلة',
            subtitle: 'أضف أجهزة الكمبيوتر والطابعات والماسحات الضوئية.',
            actionLabel: AppStrings.addDevice,
            onAction: onAdd,
          );
        }
        return ListView.separated(
          padding: EdgeInsets.only(bottom: 90.h),
          itemCount: state.devices.length,
          separatorBuilder: (_, _) => SizedBox(height: 12.h),
          itemBuilder: (_, i) => DeviceCard(
            device: state.devices[i],
            clipboardService: clipboardService,
            onTap: () => onOpenDetails(state.devices[i]),
          ),
        );
      },
    );
  }
}
