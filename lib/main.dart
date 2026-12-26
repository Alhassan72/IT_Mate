import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/constants/app_constants.dart';
import 'core/database/app_database.dart';
import 'core/security/clipboard_service.dart';
import 'core/security/vault_crypto_service.dart';
import 'core/security/vault_session_manager.dart';
import 'core/services/backup_service.dart';
import 'core/services/image_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/devices/data/data_sources/devices_local_datasource.dart';
import 'features/devices/data/repositories/devices_repository_impl.dart';
import 'features/devices/presentation/cubit/devices_cubit.dart';
import 'features/home/presentation/cubit/dashboard_cubit.dart';
import 'features/navigation/presentation/pages/main_shell_page.dart';
import 'features/notes/data/data_sources/notes_local_datasource.dart';
import 'features/notes/data/repositories/notes_repository_impl.dart';
import 'features/notes/presentation/cubit/notes_cubit.dart';
import 'features/password_vault/data/data_sources/password_vault_local_datasource.dart';
import 'features/password_vault/data/repositories/password_vault_repository_impl.dart';
import 'features/password_vault/presentation/cubit/password_vault_cubit.dart';
import 'features/problems/data/data_sources/problems_local_datasource.dart';
import 'features/problems/data/repositories/problems_repository_impl.dart';
import 'features/problems/presentation/cubit/problems_cubit.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDatabase.instance.database;
  runApp(const ItMateApp());
}

class ItMateApp extends StatefulWidget {
  const ItMateApp({super.key});

  @override
  State<ItMateApp> createState() => _ItMateAppState();
}

class _ItMateAppState extends State<ItMateApp> {
  final _db = AppDatabase.instance;
  final _imageStorage = ImageStorageService();
  final _clipboard = ClipboardService();
  late final _crypto = VaultCryptoService();
  late final _session = VaultSessionManager(_crypto);
  late final _backup = BackupService(_db, _imageStorage);

  late final _dashboardCubit = DashboardCubit(_db)..refresh();
  late final _settingsCubit = SettingsCubit(_db, _session)..loadSettings();
  late final _problemsCubit = ProblemsCubit(
    ProblemsRepositoryImpl(ProblemsLocalDataSource(_db, _imageStorage)),
    onDataChanged: _dashboardCubit.refresh,
  )..init();
  late final _devicesCubit = DevicesCubit(
    DevicesRepositoryImpl(DevicesLocalDataSource(_db)),
    onDataChanged: _dashboardCubit.refresh,
  )..loadDevices();
  late final _notesCubit = NotesCubit(
    NotesRepositoryImpl(NotesLocalDataSource(_db)),
    onDataChanged: _dashboardCubit.refresh,
  )..loadNotes();
  late final _vaultCubit = PasswordVaultCubit(
    PasswordVaultRepositoryImpl(
      PasswordVaultLocalDataSource(_db, _crypto),
      _crypto,
      _session,
    ),
    onDataChanged: _dashboardCubit.refresh,
  );

  void _reloadAllAfterRestore() {
    _settingsCubit.loadSettings();
    _problemsCubit.init();
    _devicesCubit.loadDevices();
    _notesCubit.loadNotes();
    _vaultCubit.lock();
    _dashboardCubit.refresh();
  }

  @override
  void dispose() {
    _clipboard.dispose();
    _session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _dashboardCubit),
        BlocProvider.value(value: _settingsCubit),
        BlocProvider.value(value: _problemsCubit),
        BlocProvider.value(value: _devicesCubit),
        BlocProvider.value(value: _notesCubit),
        BlocProvider.value(value: _vaultCubit),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => BlocBuilder<SettingsCubit, SettingsState>(
          builder: (_, settings) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConstants.appName,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: MainShellPage(
              imageStorage: _imageStorage,
              clipboardService: _clipboard,
              sessionManager: _session,
              backupService: _backup,
              cryptoService: _crypto,
              onRestoreCompleted: _reloadAllAfterRestore,
            ),
          ),
        ),
      ),
    );
  }
}
