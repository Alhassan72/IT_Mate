import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/password_entity.dart';
import '../cubit/password_vault_cubit.dart';

class PasswordFormPage extends StatefulWidget {
  const PasswordFormPage({super.key, this.existing});
  final PasswordEntity? existing;

  @override
  State<PasswordFormPage> createState() => _PasswordFormPageState();
}

class _PasswordFormPageState extends State<PasswordFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _serviceCtrl = TextEditingController(text: widget.existing?.serviceName ?? '');
  late final _userCtrl = TextEditingController(text: widget.existing?.username ?? '');
  late final _pwdCtrl = TextEditingController(text: widget.existing?.password ?? '');
  late final _notesCtrl = TextEditingController(text: widget.existing?.notes ?? '');
  bool _saving = false;

  @override
  void dispose() {
    _serviceCtrl.dispose();
    _userCtrl.dispose();
    _pwdCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBackAppBar(
        title: widget.existing == null ? 'إضافة كلمة مرور' : 'تعديل كلمة المرور',
      ),
      bottomNavigationBar: AppStickyBottomBar(
        child: AppPrimaryButton(
          label: 'حفظ في الخزنة',
          icon: Icons.save_outlined,
          isLoading: _saving,
          onPressed: _save,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            AppCard(
              child: Column(
                children: [
                  AppTextField(
                    label: 'اسم الخدمة أو البرنامج',
                    controller: _serviceCtrl,
                    hint: 'مثال: FortiGate Firewall',
                    validator: (v) => Validators.required(v, label: 'اسم الخدمة'),
                  ),
                  SizedBox(height: 14.h),
                  AppTextField(
                    label: 'اسم المستخدم',
                    controller: _userCtrl,
                    hint: 'admin_net',
                    isMono: true,
                    validator: (v) => Validators.required(v, label: 'اسم المستخدم'),
                  ),
                  SizedBox(height: 14.h),
                  AppTextField(
                    label: 'كلمة المرور',
                    controller: _pwdCtrl,
                    hint: '••••••••••',
                    isPassword: true,
                    isLtr: true,
                    validator: (v) => Validators.required(v, label: 'كلمة المرور'),
                  ),
                  SizedBox(height: 14.h),
                  AppTextField(
                    label: 'ملاحظات إضافية',
                    controller: _notesCtrl,
                    hint: 'رابط الدخول أو رقم المنفذ أو تعليمات التحقق...',
                    minLines: 3,
                    maxLines: 6,
                  ),
                  SizedBox(height: 14.h),
                  const AppInfoBanner(
                    text: 'يتم تشفير كلمة المرور قبل حفظها في التخزين الآمن.',
                    icon: Icons.shield_outlined,
                    backgroundColor: AppColors.successContainer,
                    foregroundColor: AppColors.onSuccessContainer,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final ok = await context.read<PasswordVaultCubit>().savePassword(
          existing: widget.existing,
          serviceName: _serviceCtrl.text,
          username: _userCtrl.text,
          password: _pwdCtrl.text,
          notes: _notesCtrl.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      AppSnackBar.show(context, AppStrings.savedSuccess, type: SnackBarType.success);
      Navigator.of(context).pop(true);
    }
  }
}
