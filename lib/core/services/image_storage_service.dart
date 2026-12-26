import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../database/db_tables.dart';

class ImageStorageService {
  final _uuid = const Uuid();

  Future<Directory> _ensureDir(String subFolder) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'images', subFolder));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> getImagesRootPath() async {
    final base = await getApplicationDocumentsDirectory();
    return p.join(base.path, 'images');
  }

  Future<String> saveOriginalImage(File sourceFile) async {
    final dir = await _ensureDir('original');
    final ext = p.extension(sourceFile.path).isEmpty
        ? '.jpg'
        : p.extension(sourceFile.path);
    final destPath = p.join(dir.path, '${_uuid.v4()}$ext');
    await sourceFile.copy(destPath);
    return destPath;
  }

  Future<String> saveAnnotatedBytes(Uint8List pngBytes, {String? existingPath}) async {
    final dir = await _ensureDir('annotated');
    final destPath = existingPath != null && existingPath.contains('annotated')
        ? existingPath
        : p.join(dir.path, '${_uuid.v4()}.png');
    final file = File(destPath);
    await file.writeAsBytes(pngBytes, flush: true);
    return destPath;
  }

  Future<void> safeDeleteIfUnreferenced(Database db, String? filePath) async {
    if (filePath == null || filePath.isEmpty) return;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM ${DbTables.stepImages} '
      'WHERE original_path = ? OR annotated_path = ?',
      [filePath, filePath],
    );
    final count = Sqflite.firstIntValue(rows) ?? 0;
    if (count == 0) {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    }
  }
}
