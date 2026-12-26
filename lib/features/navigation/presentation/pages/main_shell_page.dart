import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/security/vault_crypto_service.dart';
import '../../../../core/security/vault_session_manager.dart';
import '../../../../core/services/backup_service.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../../../devices/presentation/pages/devices_list_page.dart';
import '../../../devices/presentation/pages/select_device_type_page.dart';
import '../../../home/presentation/cubit/dashboard_cubit.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../more/presentation/pages/more_page.dart';
import '../../../notes/presentation/cubit/notes_cubit.dart';
import '../../../notes/presentation/pages/note_form_page.dart';
import '../../../notes/presentation/pages/notes_list_page.dart';
import '../../../password_vault/presentation/cubit/password_vault_cubit.dart';
import '../../../password_vault/presentation/pages/password_vault_page.dart';
import '../../../problems/presentation/cubit/problems_cubit.dart';
import '../../../problems/presentation/pages/problem_details_page.dart';
import '../../../problems/presentation/pages/problem_form_page.dart';
import '../../../problems/presentation/pages/problems_list_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({
    super.key,
    required this.imageStorage,
    required this.clipboardService,
    required this.sessionManager,
    required this.backupService,
    required this.cryptoService,
    required this.onRestoreCompleted,
  });

  final ImageStorageService imageStorage;
  final ClipboardService clipboardService;
  final VaultSessionManager sessionManager;
  final BackupService backupService;
  final VaultCryptoService cryptoService;
  final VoidCallback onRestoreCompleted;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onOpenSettings: _openSettings,
        onAddProblem: _openAddProblem,
        onAddDevice: _openAddDevice,
        onAddPassword: _openPasswords,
        onAddNote: _openAddNote,
        onOpenProblemsTab: () => setState(() => _index = 1),
        onOpenProblemDetails: _openProblemById,
      ),
      ProblemsListPage(
        imageStorage: widget.imageStorage,
        clipboardService: widget.clipboardService,
      ),
      DevicesListPage(clipboardService: widget.clipboardService),
      MorePage(
        onOpenPasswords: _openPasswords,
        onOpenNotes: _openNotes,
        onOpenSettings: _openSettings,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _index,
        onTap: (i) {
          setState(() => _index = i);
          if (i == 0 || i == 3) context.read<DashboardCubit>().refresh();
        },
      ),
    );
  }

  void _openSettings() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => SettingsPage(
            backupService: widget.backupService,
            cryptoService: widget.cryptoService,
            onRestoreCompleted: widget.onRestoreCompleted,
          ),
        ),
      );

  void _openAddProblem() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<ProblemsCubit>(),
            child: ProblemFormPage(imageStorage: widget.imageStorage),
          ),
        ),
      );

  void _openAddDevice() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<DevicesCubit>(),
            child: const SelectDeviceTypePage(),
          ),
        ),
      );

  void _openAddNote() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<NotesCubit>(),
            child: const NoteFormPage(),
          ),
        ),
      );

  void _openNotes() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<NotesCubit>(),
            child: const NotesListPage(),
          ),
        ),
      );

  void _openPasswords() => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<PasswordVaultCubit>(),
            child: PasswordVaultPage(
              clipboardService: widget.clipboardService,
              sessionManager: widget.sessionManager,
            ),
          ),
        ),
      );

  Future<void> _openProblemById(String id) async {
    final cubit = context.read<ProblemsCubit>();
    final full = await cubit.getDetails(id);
    if (full == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: ProblemDetailsPage(
            problem: full,
            imageStorage: widget.imageStorage,
            clipboardService: widget.clipboardService,
          ),
        ),
      ),
    );
  }
}
