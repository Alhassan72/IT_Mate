import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart' hide DeviceType;
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';

class DeviceFormFields extends StatelessWidget {
  const DeviceFormFields({
    super.key,
    required this.isComputer,
    required this.userNameCtrl,
    required this.deviceNameCtrl,
    required this.deptCtrl,
    required this.winUserCtrl,
    required this.hostCtrl,
    required this.modelCtrl,
    required this.ipCtrl,
  });

  final bool isComputer;
  final TextEditingController userNameCtrl;
  final TextEditingController deviceNameCtrl;
  final TextEditingController deptCtrl;
  final TextEditingController winUserCtrl;
  final TextEditingController hostCtrl;
  final TextEditingController modelCtrl;
  final TextEditingController ipCtrl;

  @override
  Widget build(BuildContext context) {
    final ipField = AppTextField(
      label: 'عنوان IP',
      controller: ipCtrl,
      hint: '192.168.10.112',
      isMono: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: Validators.optionalIpAddress,
      helperText: 'اختياري — لوحة مفاتيح رقمية لسهولة إدخال عنوان الشبكة',
    );

    return AppCard(
      child: Column(
        children: isComputer
            ? [
                AppTextField(label: 'اسم الشخص المستخدم للجهاز', controller: userNameCtrl, hint: 'مثال: خالد المنصور', validator: (v) => Validators.required(v, label: 'اسم المستخدم')),
                SizedBox(height: 14.h),
                AppTextField(label: 'اسم القسم', controller: deptCtrl, hint: 'مثال: المالية والمحاسبة', validator: (v) => Validators.required(v, label: 'اسم القسم')),
                SizedBox(height: 14.h),
                AppTextField(label: 'اسم المستخدم على الجهاز', controller: winUserCtrl, hint: 'k.mansour', isMono: true),
                SizedBox(height: 14.h),
                AppTextField(label: 'اسم الماكينة (Hostname)', controller: hostCtrl, hint: 'PC-ACC-04', isMono: true, validator: (v) => Validators.required(v, label: 'اسم الماكينة')),
                SizedBox(height: 14.h),
                AppTextField(label: 'نوع الجهاز / الموديل', controller: modelCtrl, hint: 'مثال: Dell OptiPlex 7010'),
                SizedBox(height: 14.h),
                ipField,
              ]
            : [
                AppTextField(label: 'اسم الجهاز', controller: deviceNameCtrl, hint: 'مثال: HP LaserJet Pro M404dn', validator: (v) => Validators.required(v, label: 'اسم الجهاز')),
                SizedBox(height: 14.h),
                AppTextField(label: 'اسم القسم', controller: deptCtrl, hint: 'مثال: قسم المحاسبة - الطابق الثاني', validator: (v) => Validators.required(v, label: 'اسم القسم')),
                SizedBox(height: 14.h),
                ipField,
              ],
      ),
    );
  }
}
