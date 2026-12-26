import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/db_tables.dart';
import '../../../../core/security/vault_session_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.light,
    this.autoLockMinutes = AppConstants.defaultAutoLockMinutes,
  });

  final ThemeMode themeMode;
  final int autoLockMinutes;

  bool get isDark => themeMode == ThemeMode.dark;

  SettingsState copyWith({ThemeMode? themeMode, int? autoLockMinutes}) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      );

  @override
  List<Object?> get props => [themeMode, autoLockMinutes];
}

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._appDatabase, this._sessionManager)
      : super(const SettingsState());

  final AppDatabase _appDatabase;
  final VaultSessionManager _sessionManager;

  Future<void> loadSettings() async {
    final db = await _appDatabase.database;
    final rows = await db.query(DbTables.appSettings);
    final map = {for (final r in rows) r['key'] as String: r['value'] as String};
    final isDark = map[AppConstants.keyThemeMode] == 'dark';
    final minutes = int.tryParse(map[AppConstants.keyAutoLockMinutes] ?? '') ??
        AppConstants.defaultAutoLockMinutes;
    _sessionManager.updateTimeout(minutes);
    emit(SettingsState(
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      autoLockMinutes: minutes,
    ));
  }

  Future<void> toggleDarkMode(bool isDark) async {
    final db = await _appDatabase.database;
    await db.insert(
      DbTables.appSettings,
      {'key': AppConstants.keyThemeMode, 'value': isDark ? 'dark' : 'light'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    emit(state.copyWith(themeMode: isDark ? ThemeMode.dark : ThemeMode.light));
  }

  Future<void> setAutoLockMinutes(int minutes) async {
    final db = await _appDatabase.database;
    await db.insert(
      DbTables.appSettings,
      {'key': AppConstants.keyAutoLockMinutes, 'value': '$minutes'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    _sessionManager.updateTimeout(minutes);
    emit(state.copyWith(autoLockMinutes: minutes));
  }
}
