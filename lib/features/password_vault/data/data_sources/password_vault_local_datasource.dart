import '../../../../core/database/app_database.dart';
import '../../../../core/database/db_tables.dart';
import '../../../../core/security/vault_crypto_service.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/password_entity.dart';

class PasswordVaultLocalDataSource {
  PasswordVaultLocalDataSource(this._appDatabase, this._crypto);

  final AppDatabase _appDatabase;
  final VaultCryptoService _crypto;

  Future<List<PasswordEntity>> getPasswords({String query = ''}) async {
    final db = await _appDatabase.database;
    final q = query.trim();
    final rows = q.isEmpty
        ? await db.query(DbTables.passwords, orderBy: 'updated_at DESC')
        : await db.query(
            DbTables.passwords,
            where: 'service_name LIKE ? OR username LIKE ?',
            whereArgs: ['%$q%', '%$q%'],
            orderBy: 'updated_at DESC',
          );

    final list = <PasswordEntity>[];
    for (final row in rows) {
      final iv = row['iv'] as String;
      final encPwd = row['encrypted_password'] as String;
      final encNotes = row['encrypted_notes'] as String?;
      final pwd = await _crypto.decryptText(encPwd, iv);
      final notes = (encNotes != null && encNotes.isNotEmpty)
          ? await _decodeNotes(encNotes)
          : null;
      list.add(PasswordEntity(
        id: row['id'] as String,
        serviceName: row['service_name'] as String,
        username: row['username'] as String,
        password: pwd,
        notes: notes,
        createdAt: DateFormatter.parseIso(row['created_at'] as String?),
        updatedAt: DateFormatter.parseIso(row['updated_at'] as String?),
      ));
    }
    return list;
  }

  Future<void> save(PasswordEntity entry, {required bool isNew}) async {
    final db = await _appDatabase.database;
    final encPwd = await _crypto.encryptText(entry.password);
    String? packedNotes;
    if ((entry.notes ?? '').trim().isNotEmpty) {
      final encN = await _crypto.encryptText(entry.notes!.trim());
      packedNotes = '${encN.ivBase64}:${encN.cipherBase64}';
    }

    final map = {
      'id': entry.id,
      'service_name': entry.serviceName,
      'username': entry.username,
      'encrypted_password': encPwd.cipherBase64,
      'encrypted_notes': packedNotes,
      'iv': encPwd.ivBase64,
      'created_at': entry.createdAt.toIso8601String(),
      'updated_at': entry.updatedAt.toIso8601String(),
    };

    if (isNew) {
      await db.insert(DbTables.passwords, map);
      await _appDatabase.logActivity(
        entityType: 'password',
        entityId: entry.id,
        action: 'created',
        title: 'تمت إضافة بيانات دخول: ${entry.serviceName}',
        subtitle: 'كلمات المرور',
      );
    } else {
      await db.update(DbTables.passwords, map, where: 'id = ?', whereArgs: [entry.id]);
    }
  }

  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(DbTables.passwords, where: 'id = ?', whereArgs: [id]);
  }

  Future<String?> _decodeNotes(String packed) async {
    final sep = packed.indexOf(':');
    if (sep <= 0) return null;
    final iv = packed.substring(0, sep);
    final cipher = packed.substring(sep + 1);
    return _crypto.decryptText(cipher, iv);
  }
}
