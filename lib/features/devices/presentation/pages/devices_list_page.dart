import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';
import '../cubit/devices_cubit.dart';
import '../cubit/devices_state.dart';
import '../widgets/devices_list_sections.dart';
import 'device_details_page.dart';
import 'select_device_type_page.dart';

class DevicesListPage extends StatelessWidget {
  const DevicesListPage({super.key, required this.clipboardService});
  final ClipboardService clipboardService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: AppFab(onPressed: () => _openAdd(context)),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              SizedBox(height: 12.h),
              BlocBuilder<DevicesCubit, DevicesState>(
                buildWhen: (p, c) => p.devices.length != c.devices.length,
                builder: (context, state) => AppHeader(
                  title: 'الأجهزة وعناوين IP',
                  subtitle: '${state.devices.length} جهازاً مسجلاً في الشبكة',
                  trailing: AppPrimaryButton(
                    label: AppStrings.addDevice,
                    icon: Icons.add_rounded,
                    expanded: false,
                    height: 38,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    onPressed: () => _openAdd(context),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              AppSearchBar(
                hint: 'ابحث باسم الجهاز أو IP أو القسم...',
                onChanged: (q) => context.read<DevicesCubit>().loadDevices(query: q),
              ),
              SizedBox(height: 12.h),
              const DevicesFilterChips(),
              SizedBox(height: 14.h),
              Expanded(
                child: DevicesListBody(
                  clipboardService: clipboardService,
                  onAdd: () => _openAdd(context),
                  onOpenDetails: (d) => _openDetails(context, d),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAdd(BuildContext context) {
    final cubit = context.read<DevicesCubit>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: cubit, child: const SelectDeviceTypePage()),
    ));
  }

  void _openDetails(BuildContext context, DeviceEntity device) {
    final cubit = context.read<DevicesCubit>();
    cubit.markOpened(device.id);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: DeviceDetailsPage(device: device, clipboardService: clipboardService),
      ),
    ));
  }
}
