import '../../../../core/database/app_database.dart';
import '../../../../core/database/db_tables.dart';
import '../../domain/entities/device_entity.dart';
import '../models/device_model.dart';

class DevicesLocalDataSource {
  DevicesLocalDataSource(this._appDatabase);
  final AppDatabase _appDatabase;

  Future<List<DeviceModel>> getDevices({
    String query = '',
    DeviceType? filterType,
  }) async {
    final db = await _appDatabase.database;
    final where = <String>[];
    final args = <Object?>[];

    if (filterType != null) {
      where.add('device_type = ?');
      args.add(filterType.dbValue);
    }
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add(
        '(device_name LIKE ? OR computer_name LIKE ? OR windows_username LIKE ? '
        'OR user_name LIKE ? OR department LIKE ? OR ip_address LIKE ?)',
      );
      args.addAll(List.filled(6, '%$q%'));
    }

    final rows = await db.query(
      DbTables.devices,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'updated_at DESC',
    );
    return rows.map(DeviceModel.fromMap).toList();
  }

  Future<void> insert(DeviceModel model) async {
    final db = await _appDatabase.database;
    await db.insert(DbTables.devices, model.toMap());
    await _appDatabase.logActivity(
      entityType: 'device',
      entityId: model.id,
      action: 'created',
      title: 'تمت إضافة جهاز: ${model.displayTitle}',
      subtitle: model.ipAddress?.isNotEmpty == true
          ? model.ipAddress!
          : model.department,
    );
  }

  Future<void> update(DeviceModel model) async {
    final db = await _appDatabase.database;
    await db.update(
      DbTables.devices,
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
    await _appDatabase.logActivity(
      entityType: 'device',
      entityId: model.id,
      action: 'updated',
      title: 'تحديث جهاز: ${model.displayTitle}',
      subtitle: model.ipAddress?.isNotEmpty == true
          ? model.ipAddress!
          : model.department,
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(DbTables.devices, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markOpened(String id) async {
    final db = await _appDatabase.database;
    await db.update(
      DbTables.devices,
      {'last_opened_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
