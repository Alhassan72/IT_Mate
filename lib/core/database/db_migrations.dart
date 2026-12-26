import 'package:sqflite/sqflite.dart';
import '../constants/app_constants.dart';
import 'db_tables.dart';

abstract final class DbMigrations {
  static Future<void> createV1(Database db) async {
    await db.execute('''
      CREATE TABLE ${DbTables.problemCategories} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        color_hex TEXT NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.problems} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category_id TEXT NOT NULL,
        tags_json TEXT NOT NULL DEFAULT '[]',
        last_opened_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES ${DbTables.problemCategories}(id)
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.problemSteps} (
        id TEXT PRIMARY KEY,
        problem_id TEXT NOT NULL,
        step_order INTEGER NOT NULL,
        title TEXT,
        description TEXT NOT NULL DEFAULT '',
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (problem_id) REFERENCES ${DbTables.problems}(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.stepImages} (
        id TEXT PRIMARY KEY,
        step_id TEXT NOT NULL,
        original_path TEXT NOT NULL,
        annotated_path TEXT,
        annotations_json TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (step_id) REFERENCES ${DbTables.problemSteps}(id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.devices} (
        id TEXT PRIMARY KEY,
        device_type TEXT NOT NULL,
        user_name TEXT,
        device_name TEXT,
        department TEXT NOT NULL DEFAULT '',
        windows_username TEXT,
        computer_name TEXT,
        device_model TEXT,
        ip_address TEXT,
        last_opened_at TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.passwords} (
        id TEXT PRIMARY KEY,
        service_name TEXT NOT NULL,
        username TEXT NOT NULL,
        encrypted_password TEXT NOT NULL,
        encrypted_notes TEXT,
        iv TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.notes} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.appSettings} (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.recentActivity} (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        action TEXT NOT NULL,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await _seedDefaults(db);
  }

  static Future<void> _seedDefaults(Database db) async {
    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final cat in AppConstants.defaultCategories) {
      batch.insert(
        DbTables.problemCategories,
        {
          'id': cat['id']!,
          'name': cat['name']!,
          'color_hex': cat['color']!,
          'is_default': 1,
          'created_at': now,
          'updated_at': now,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    batch.insert(
      DbTables.appSettings,
      {'key': AppConstants.keyThemeMode, 'value': 'light'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    batch.insert(
      DbTables.appSettings,
      {
        'key': AppConstants.keyAutoLockMinutes,
        'value': '${AppConstants.defaultAutoLockMinutes}',
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await batch.commit(noResult: true);
  }
}
