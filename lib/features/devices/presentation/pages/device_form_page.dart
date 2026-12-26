import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/device_entity.dart';
import '../cubit/devices_cubit.dart';
import '../widgets/device_form_fields.dart';

class DeviceFormPage extends StatefulWidget {
  const DeviceFormPage({super.key, required this.type, this.existing});
  final DeviceType type;
  final DeviceEntity? existing;

  @override
  State<DeviceFormPage> createState() => _DeviceFormPageState();
}

class _DeviceFormPageState extends State<DeviceFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _userNameCtrl = TextEditingController(text: widget.existing?.userName ?? '');
  late final _deviceNameCtrl = TextEditingController(text: widget.existing?.deviceName ?? '');
  late final _deptCtrl = TextEditingController(text: widget.existing?.department ?? '');
  late final _winUserCtrl = TextEditingController(text: widget.existing?.windowsUsername ?? '');
  late final _hostCtrl = TextEditingController(text: widget.existing?.computerName ?? '');
  late final _modelCtrl = TextEditingController(text: widget.existing?.deviceModel ?? '');
  late final _ipCtrl = TextEditingController(text: widget.existing?.ipAddress ?? '');
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_userNameCtrl, _deviceNameCtrl, _deptCtrl, _winUserCtrl, _hostCtrl, _modelCtrl, _ipCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isComputer = widget.type.isComputer;
    final title = widget.existing != null
        ? 'تعديل ${widget.type.labelAr}'
        : (isComputer ? 'إضافة كمبيوتر أو لابتوب' : 'إضافة طابعة أو Scanner');
    return Scaffold(
      appBar: AppBackAppBar(title: title, subtitle: isComputer ? 'بيانات المستخدم والشبكة' : 'الأجهزة الطرفية الشبكية'),
      bottomNavigationBar: AppStickyBottomBar(
        child: AppPrimaryButton(label: 'حفظ الجهاز', icon: Icons.save_outlined, isLoading: _saving, onPressed: _save),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            DeviceFormFields(
              isComputer: isComputer,
              userNameCtrl: _userNameCtrl,
              deviceNameCtrl: _deviceNameCtrl,
              deptCtrl: _deptCtrl,
              winUserCtrl: _winUserCtrl,
              hostCtrl: _hostCtrl,
              modelCtrl: _modelCtrl,
              ipCtrl: _ipCtrl,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<DevicesCubit>().saveDevice(
          existing: widget.existing,
          type: widget.type,
          department: _deptCtrl.text,
          userName: _userNameCtrl.text,
          deviceName: _deviceNameCtrl.text,
          windowsUsername: _winUserCtrl.text,
          computerName: _hostCtrl.text,
          deviceModel: _modelCtrl.text,
          ipAddress: _ipCtrl.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      AppSnackBar.show(context, AppStrings.savedSuccess, type: SnackBarType.success);
      Navigator.of(context).pop(true);
    }
  }
}
