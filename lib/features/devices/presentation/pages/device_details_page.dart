import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';
import '../cubit/devices_cubit.dart';
import '../cubit/devices_state.dart';
import '../widgets/device_details_widgets.dart';
import 'device_form_page.dart';

class DeviceDetailsPage extends StatelessWidget {
  const DeviceDetailsPage({
    super.key,
    required this.device,
    required this.clipboardService,
  });

  final DeviceEntity device;
  final ClipboardService clipboardService;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DevicesCubit, DevicesState>(
      builder: (context, state) {
        final current = state.devices.cast<DeviceEntity?>().firstWhere(
              (d) => d?.id == device.id,
              orElse: () => device,
            ) ??
            device;

        return Scaffold(
          appBar: AppBackAppBar(
            title: 'تفاصيل الجهاز',
            actions: [
              IconButton(
                icon: Icon(Icons.edit_outlined, size: 22.sp),
                onPressed: () => _edit(context, current),
              ),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.all(16.w),
            children: [
              DeviceIpHeroCard(device: current, clipboardService: clipboardService),
              SizedBox(height: 14.h),
              DeviceDetailRowsCard(device: current),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: AppActionButton(
                      label: AppStrings.edit,
                      icon: Icons.edit_outlined,
                      backgroundColor: AppColors.secondaryContainerLight,
                      foregroundColor: AppColors.secondaryLight,
                      height: 46,
                      onTap: () => _edit(context, current),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: AppActionButton(
                      label: AppStrings.delete,
                      icon: Icons.delete_outline_rounded,
                      backgroundColor: AppColors.errorContainerLight,
                      foregroundColor: AppColors.errorLight,
                      height: 46,
                      onTap: () => _delete(context, current),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _edit(BuildContext context, DeviceEntity current) {
    final cubit = context.read<DevicesCubit>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: cubit, child: DeviceFormPage(type: current.type, existing: current)),
    ));
  }

  Future<void> _delete(BuildContext context, DeviceEntity current) async {
    final ok = await AppConfirmDialog.show(context, title: AppStrings.confirmDeleteTitle, message: 'هل تريد حذف الجهاز "${current.displayTitle}"؟');
    if (!ok || !context.mounted) return;
    final deleted = await context.read<DevicesCubit>().deleteDevice(current.id);
    if (deleted && context.mounted) {
      AppSnackBar.show(context, AppStrings.deletedSuccess, type: SnackBarType.success);
      Navigator.of(context).pop();
    }
  }
}
