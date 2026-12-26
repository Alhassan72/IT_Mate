import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/password_vault_cubit.dart';

class VaultLockCard extends StatefulWidget {
  const VaultLockCard({super.key, required this.isSetupMode});
  final bool isSetupMode;

  @override
  State<VaultLockCard> createState() => _VaultLockCardState();
}

class _VaultLockCardState extends State<VaultLockCard> {
  final _formKey = GlobalKey<FormState>();
  final _pwdCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _pwdCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final setup = widget.isSetupMode;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: AppCard(
          padding: EdgeInsets.all(22.w),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppIconBox(
                  icon: setup ? Icons.shield_outlined : Icons.lock_outline_rounded,
                  backgroundColor: AppColors.secondaryContainerLight,
                  iconColor: AppColors.navy,
                  size: 62,
                  iconSize: 30,
                  radius: 99,
                ),
                SizedBox(height: 16.h),
                Text(
                  setup ? 'إعداد كلمة المرور الرئيسية' : 'الخزنة مقفلة',
                  style: AppTextStyles.headlineMd.copyWith(color: scheme.onSurface),
                ),
                SizedBox(height: 6.h),
                Text(
                  setup
                      ? 'اختر كلمة مرور قوية لحماية بيانات الدخول. لا تُحفظ كنص مقروء.'
                      : 'أدخل كلمة المرور الرئيسية للوصول إلى بيانات الدخول المشفرة.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMd.copyWith(color: scheme.onSurfaceVariant),
                ),
                SizedBox(height: 20.h),
                AppTextField(
                  label: 'كلمة المرور الرئيسية',
                  controller: _pwdCtrl,
                  hint: '••••••••',
                  isPassword: true,
                  isLtr: true,
                  validator: Validators.masterPassword,
                ),
                if (setup) ...[
                  SizedBox(height: 12.h),
                  AppTextField(
                    label: 'تأكيد كلمة المرور',
                    controller: _confirmCtrl,
                    hint: '••••••••',
                    isPassword: true,
                    isLtr: true,
                    validator: (v) => Validators.confirmPassword(v, _pwdCtrl.text),
                  ),
                ],
                if (_error != null) ...[
                  SizedBox(height: 10.h),
                  Text(
                    _error!,
                    style: AppTextStyles.labelMd.copyWith(color: AppColors.errorLight),
                  ),
                ],
                SizedBox(height: 18.h),
                AppPrimaryButton(
                  label: setup ? 'إنشاء وفتح الخزنة' : 'فتح الخزنة',
                  icon: setup ? Icons.verified_user_outlined : Icons.lock_open_rounded,
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
                if (!setup) ...[
                  SizedBox(height: 10.h),
                  AppActionButton(
                    label: 'المصادقة بالبصمة (متاح لاحقاً)',
                    icon: Icons.fingerprint_rounded,
                    backgroundColor: Theme.of(context).brightness == Brightness.light
                        ? const Color(0xFFF1F5F9)
                        : const Color(0xFF273549),
                    foregroundColor: scheme.onSurfaceVariant,
                    height: 46,
                    onTap: null,
                  ),
                ],
                SizedBox(height: 14.h),
                const AppInfoBanner(
                  text: 'تشفير محلي آمن AES-256 • لا تُحفظ كنص مقروء',
                  icon: Icons.verified_user_outlined,
                  backgroundColor: AppColors.successContainer,
                  foregroundColor: AppColors.onSuccessContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final cubit = context.read<PasswordVaultCubit>();
    final ok = widget.isSetupMode
        ? await cubit.setupMaster(_pwdCtrl.text)
        : await cubit.unlock(_pwdCtrl.text);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (!ok) _error = cubit.state.errorMessage ?? 'كلمة المرور غير صحيحة';
    });
  }
}
