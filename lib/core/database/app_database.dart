import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../constants/app_constants.dart';
import 'db_migrations.dart';
import 'db_tables.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _database;
  final _uuid = const Uuid();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<String> getDatabasePath() async {
    final dir = await getDatabasesPath();
    return p.join(dir, AppConstants.dbName);
  }

  Future<Database> _open() async {
    final path = await getDatabasePath();
    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await DbMigrations.createV1(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Future migrations go here cleanly without destroying data.
      },
    );
  }

  Future<void> logActivity({
    required String entityType,
    required String entityId,
    required String action,
    required String title,
    String subtitle = '',
  }) async {
    final db = await database;
    await db.insert(DbTables.recentActivity, {
      'id': _uuid.v4(),
      'entity_type': entityType,
      'entity_id': entityId,
      'action': action,
      'title': title,
      'subtitle': subtitle,
      'created_at': DateTime.now().toIso8601String(),
    });
    // Keep last 50 activity entries
    await db.execute('''
      DELETE FROM ${DbTables.recentActivity}
      WHERE id NOT IN (
        SELECT id FROM ${DbTables.recentActivity}
        ORDER BY created_at DESC LIMIT 50
      )
    ''');
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<void> reopen() async {
    await close();
    _database = await _open();
  }
}
