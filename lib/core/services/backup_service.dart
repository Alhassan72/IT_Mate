import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../errors/exceptions.dart';
import 'image_storage_service.dart';

class BackupService {
  BackupService(this._db, this._imageStorage);

  final AppDatabase _db;
  final ImageStorageService _imageStorage;
  final _aesGcm = AesGcm.with256bits();
  final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 50000,
    bits: 256,
  );

  Future<File> createEncryptedBackup(String password) async {
    await _db.close();
    try {
      final archive = Archive();
      final dbFile = File(await _db.getDatabasePath());
      if (await dbFile.exists()) {
        final dbBytes = await dbFile.readAsBytes();
        archive.addFile(ArchiveFile(AppConstants.dbName, dbBytes.length, dbBytes));
      }

      final imagesRoot = Directory(await _imageStorage.getImagesRootPath());
      if (await imagesRoot.exists()) {
        await for (final entity in imagesRoot.list(recursive: true)) {
          if (entity is File) {
            final rel = p.relative(entity.path, from: imagesRoot.path);
            final bytes = await entity.readAsBytes();
            archive.addFile(ArchiveFile('images/$rel', bytes.length, bytes));
          }
        }
      }

      final meta = utf8.encode(jsonEncode({
        'app': AppConstants.appName,
        'version': AppConstants.appVersion,
        'createdAt': DateTime.now().toIso8601String(),
      }));
      archive.addFile(ArchiveFile('metadata.json', meta.length, meta));

      final zipBytes = ZipEncoder().encode(archive);
      final encrypted = await _encryptBytes(zipBytes, password);
      final dir = await getApplicationDocumentsDirectory();
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final outFile = File(p.join(dir.path, 'it_mate_backup_$stamp.itmbak'));
      await outFile.writeAsBytes(encrypted, flush: true);
      return outFile;
    } finally {
      await _db.reopen();
    }
  }

  Future<void> restoreEncryptedBackup(File backupFile, String password) async {
    final raw = await backupFile.readAsBytes();
    final zipBytes = await _decryptBytes(raw, password);
    final archive = ZipDecoder().decodeBytes(zipBytes);

    await _db.close();
    try {
      final dbPath = await _db.getDatabasePath();
      final imagesRootPath = await _imageStorage.getImagesRootPath();
      for (final file in archive) {
        if (!file.isFile) continue;
        final data = file.content as List<int>;
        if (file.name == AppConstants.dbName) {
          final target = File(dbPath);
          await target.parent.create(recursive: true);
          await target.writeAsBytes(data, flush: true);
        } else if (file.name.startsWith('images/')) {
          final rel = file.name.substring('images/'.length);
          final target = File(p.join(imagesRootPath, rel));
          await target.parent.create(recursive: true);
          await target.writeAsBytes(data, flush: true);
        }
      }
    } finally {
      await _db.reopen();
    }
  }

  Future<List<int>> _encryptBytes(List<int> plain, String password) async {
    final rand = Random.secure();
    final salt = List<int>.generate(16, (_) => rand.nextInt(256));
    final nonce = List<int>.generate(12, (_) => rand.nextInt(256));
    final key = await _pbkdf2.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    final box = await _aesGcm.encrypt(plain, secretKey: key, nonce: nonce);
    return <int>[...salt, ...nonce, ...box.mac.bytes, ...box.cipherText];
  }

  Future<List<int>> _decryptBytes(List<int> data, String password) async {
    if (data.length < 44) throw const BackupException('ملف النسخة الاحتياطية غير صالح');
    try {
      final salt = data.sublist(0, 16);
      final nonce = data.sublist(16, 28);
      final mac = Mac(data.sublist(28, 44));
      final cipher = data.sublist(44);
      final key = await _pbkdf2.deriveKey(
        secretKey: SecretKey(utf8.encode(password)),
        nonce: salt,
      );
      return await _aesGcm.decrypt(
        SecretBox(cipher, nonce: nonce, mac: mac),
        secretKey: key,
      );
    } catch (_) {
      throw const BackupException('كلمة المرور غير صحيحة أو الملف تالف');
    }
  }
}
