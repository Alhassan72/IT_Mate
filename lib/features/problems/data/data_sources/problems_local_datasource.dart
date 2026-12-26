import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/db_tables.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/problem_entities.dart';
import '../../domain/repositories/problems_repository.dart';

class ProblemsLocalDataSource {
  ProblemsLocalDataSource(this._appDatabase, this._imageStorage);
  final AppDatabase _appDatabase;
  final ImageStorageService _imageStorage;

  Future<List<ProblemCategoryEntity>> getCategories() async {
    final db = await _appDatabase.database;
    final rows = await db.query(DbTables.problemCategories, orderBy: 'is_default DESC, name ASC');
    return rows.map((m) => ProblemCategoryEntity(
      id: m['id'] as String,
      name: m['name'] as String,
      colorHex: m['color_hex'] as String,
      isDefault: (m['is_default'] as int) == 1,
    )).toList();
  }

  Future<void> upsertCategory(ProblemCategoryEntity c) async {
    final db = await _appDatabase.database;
    final now = DateTime.now().toIso8601String();
    await db.insert(
      DbTables.problemCategories,
      {'id': c.id, 'name': c.name, 'color_hex': c.colorHex, 'is_default': c.isDefault ? 1 : 0, 'created_at': now, 'updated_at': now},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await _appDatabase.database;
    await db.delete(DbTables.problemCategories, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ProblemEntity>> getProblems({
    String query = '',
    String? categoryId,
    ProblemSortBy sortBy = ProblemSortBy.updatedAt,
  }) async {
    final db = await _appDatabase.database;
    final where = <String>[];
    final args = <Object?>[];
    if (categoryId != null && categoryId.isNotEmpty) {
      where.add('p.category_id = ?');
      args.add(categoryId);
    }
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add('(p.title LIKE ? OR p.description LIKE ? OR p.tags_json LIKE ? OR c.name LIKE ?)');
      args.addAll(List.filled(4, '%$q%'));
    }
    final orderCol = sortBy == ProblemSortBy.createdAt ? 'p.created_at' : 'p.updated_at';
    final sql = '''
      SELECT p.*, c.name AS cat_name, c.color_hex AS cat_color,
        (SELECT COUNT(*) FROM ${DbTables.problemSteps} s WHERE s.problem_id = p.id) AS steps_count
      FROM ${DbTables.problems} p
      INNER JOIN ${DbTables.problemCategories} c ON c.id = p.category_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY $orderCol DESC
    ''';
    final rows = await db.rawQuery(sql, args);
    return rows.map(_mapProblem).toList();
  }

  Future<ProblemEntity> getProblemDetails(String id) async {
    final db = await _appDatabase.database;
    final rows = await db.rawQuery('''
      SELECT p.*, c.name AS cat_name, c.color_hex AS cat_color
      FROM ${DbTables.problems} p
      INNER JOIN ${DbTables.problemCategories} c ON c.id = p.category_id
      WHERE p.id = ? LIMIT 1
    ''', [id]);
    if (rows.isEmpty) throw Exception('المشكلة غير موجودة');

    final stepRows = await db.query(DbTables.problemSteps, where: 'problem_id = ?', whereArgs: [id], orderBy: 'step_order ASC');
    final steps = <ProblemStepEntity>[];
    for (final s in stepRows) {
      final sid = s['id'] as String;
      final imgRows = await db.query(DbTables.stepImages, where: 'step_id = ?', whereArgs: [sid], orderBy: 'sort_order ASC');
      steps.add(ProblemStepEntity(
        id: sid,
        problemId: id,
        stepOrder: s['step_order'] as int,
        title: s['title'] as String?,
        description: (s['description'] as String?) ?? '',
        notes: s['notes'] as String?,
        images: imgRows.map((im) => StepImageEntity(
          id: im['id'] as String,
          stepId: sid,
          originalPath: im['original_path'] as String,
          annotatedPath: im['annotated_path'] as String?,
          annotationsJson: im['annotations_json'] as String?,
          sortOrder: im['sort_order'] as int,
        )).toList(),
      ));
    }
    final base = _mapProblem({...rows.first, 'steps_count': steps.length});
    return ProblemEntity(
      id: base.id, title: base.title, description: base.description,
      categoryId: base.categoryId, categoryName: base.categoryName,
      categoryColorHex: base.categoryColorHex, tags: base.tags,
      stepsCount: steps.length, steps: steps, lastOpenedAt: base.lastOpenedAt,
      createdAt: base.createdAt, updatedAt: base.updatedAt,
    );
  }

  Future<void> saveProblem(ProblemEntity p, {required bool isNew}) async {
    final db = await _appDatabase.database;
    final oldImages = <String>[];
    await db.transaction((txn) async {
      final pMap = {
        'id': p.id, 'title': p.title, 'description': p.description,
        'category_id': p.categoryId, 'tags_json': jsonEncode(p.tags),
        'last_opened_at': p.lastOpenedAt?.toIso8601String(),
        'created_at': p.createdAt.toIso8601String(),
        'updated_at': p.updatedAt.toIso8601String(),
      };
      if (isNew) {
        await txn.insert(DbTables.problems, pMap);
      } else {
        final prev = await txn.rawQuery('SELECT i.original_path, i.annotated_path FROM ${DbTables.stepImages} i INNER JOIN ${DbTables.problemSteps} s ON s.id = i.step_id WHERE s.problem_id = ?', [p.id]);
        for (final r in prev) {
          oldImages.addAll([if (r['original_path'] != null) r['original_path'] as String, if (r['annotated_path'] != null) r['annotated_path'] as String]);
        }
        await txn.update(DbTables.problems, pMap, where: 'id = ?', whereArgs: [p.id]);
        await txn.delete(DbTables.problemSteps, where: 'problem_id = ?', whereArgs: [p.id]);
      }
      final now = DateTime.now().toIso8601String();
      for (int i = 0; i < p.steps.length; i++) {
        final s = p.steps[i];
        await txn.insert(DbTables.problemSteps, {
          'id': s.id, 'problem_id': p.id, 'step_order': i + 1,
          'title': s.title, 'description': s.description, 'notes': s.notes,
          'created_at': now, 'updated_at': now,
        });
        for (int j = 0; j < s.images.length; j++) {
          final im = s.images[j];
          await txn.insert(DbTables.stepImages, {
            'id': im.id, 'step_id': s.id, 'original_path': im.originalPath,
            'annotated_path': im.annotatedPath, 'annotations_json': im.annotationsJson,
            'sort_order': j, 'created_at': now,
          });
        }
      }
    });
    for (final path in oldImages) {
      await _imageStorage.safeDeleteIfUnreferenced(db, path);
    }
    await _appDatabase.logActivity(entityType: 'problem', entityId: p.id, action: isNew ? 'created' : 'updated', title: isNew ? 'تم توثيق حل مشكلة: ${p.title}' : 'تحديث مشكلة: ${p.title}', subtitle: p.categoryName);
  }

  Future<void> deleteProblem(String id) async {
    final db = await _appDatabase.database;
    final prev = await db.rawQuery('SELECT i.original_path, i.annotated_path FROM ${DbTables.stepImages} i INNER JOIN ${DbTables.problemSteps} s ON s.id = i.step_id WHERE s.problem_id = ?', [id]);
    await db.delete(DbTables.problems, where: 'id = ?', whereArgs: [id]);
    for (final r in prev) {
      await _imageStorage.safeDeleteIfUnreferenced(db, r['original_path'] as String?);
      await _imageStorage.safeDeleteIfUnreferenced(db, r['annotated_path'] as String?);
    }
  }

  Future<void> markOpened(String id) async {
    final db = await _appDatabase.database;
    await db.update(DbTables.problems, {'last_opened_at': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [id]);
  }

  ProblemEntity _mapProblem(Map<String, dynamic> m) {
    final rawTags = jsonDecode((m['tags_json'] as String?) ?? '[]') as List<dynamic>;
    return ProblemEntity(
      id: m['id'] as String, title: m['title'] as String,
      description: m['description'] as String, categoryId: m['category_id'] as String,
      categoryName: (m['cat_name'] as String?) ?? 'Other',
      categoryColorHex: (m['cat_color'] as String?) ?? '64748B',
      tags: rawTags.map((e) => e.toString()).toList(),
      stepsCount: (m['steps_count'] as int?) ?? 0,
      lastOpenedAt: m['last_opened_at'] != null ? DateFormatter.parseIso(m['last_opened_at'] as String?) : null,
      createdAt: DateFormatter.parseIso(m['created_at'] as String?),
      updatedAt: DateFormatter.parseIso(m['updated_at'] as String?),
    );
  }
}
