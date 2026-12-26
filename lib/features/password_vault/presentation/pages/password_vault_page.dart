import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/security/vault_session_manager.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/password_entity.dart';
import '../cubit/password_vault_cubit.dart';
import '../cubit/password_vault_state.dart';
import '../widgets/vault_lock_card.dart';
import '../widgets/vault_unlocked_body.dart';
import 'password_form_page.dart';

class PasswordVaultPage extends StatefulWidget {
  const PasswordVaultPage({
    super.key,
    required this.clipboardService,
    required this.sessionManager,
  });

  final ClipboardService clipboardService;
  final VaultSessionManager sessionManager;

  @override
  State<PasswordVaultPage> createState() => _PasswordVaultPageState();
}

class _PasswordVaultPageState extends State<PasswordVaultPage> {
  @override
  void initState() {
    super.initState();
    context.read<PasswordVaultCubit>().checkVault();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => widget.sessionManager.markActivity(),
      child: BlocBuilder<PasswordVaultCubit, PasswordVaultState>(
        builder: (context, state) {
          final unlocked = state.status == VaultStatus.unlocked ||
              (state.status == VaultStatus.loading && state.passwords.isNotEmpty);
          final autoLockLabel = widget.sessionManager.autoLockMinutes > 0
              ? 'الخزنة مفتوحة • قفل تلقائي بعد ${widget.sessionManager.autoLockMinutes} د'
              : 'الخزنة مفتوحة • قفل عند إغلاق التطبيق';

          return Scaffold(
            appBar: AppBackAppBar(
              title: unlocked ? AppStrings.passwords : 'خزنة كلمات المرور',
              subtitle: unlocked ? autoLockLabel : null,
              actions: unlocked
                  ? [
                      IconButton(
                        tooltip: 'قفل الخزنة',
                        icon: Icon(Icons.lock_outline_rounded, size: 21.sp),
                        onPressed: () => context.read<PasswordVaultCubit>().lock(),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.only(end: 12.w),
                        child: AppPrimaryButton(
                          label: AppStrings.add,
                          icon: Icons.add_rounded,
                          expanded: false,
                          height: 36,
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          onPressed: () => _openForm(context),
                        ),
                      ),
                    ]
                  : null,
            ),
            body: switch (state.status) {
              VaultStatus.checking || VaultStatus.loading => const AppLoadingState(),
              VaultStatus.setupRequired => const VaultLockCard(isSetupMode: true),
              VaultStatus.locked => const VaultLockCard(isSetupMode: false),
              VaultStatus.error => AppErrorState(
                  message: state.errorMessage ?? 'حدث خطأ',
                  onRetry: () => context.read<PasswordVaultCubit>().checkVault(),
                ),
              VaultStatus.unlocked => VaultUnlockedBody(
                  state: state,
                  clipboardService: widget.clipboardService,
                  onEdit: (e) => _openForm(context, existing: e),
                  onAdd: () => _openForm(context),
                ),
            },
          );
        },
      ),
    );
  }

  void _openForm(BuildContext context, {PasswordEntity? existing}) {
    final cubit = context.read<PasswordVaultCubit>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: cubit, child: PasswordFormPage(existing: existing)),
    ));
  }
}
