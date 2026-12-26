import '../../../../core/database/app_database.dart';
import '../../../../core/database/db_tables.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class NotesLocalDataSource {
  NotesLocalDataSource(this._appDatabase);
  final AppDatabase _appDatabase;

  Future<List<NoteModel>> getNotes({
    String query = '',
    NoteSortBy sortBy = NoteSortBy.updatedAt,
  }) async {
    final db = await _appDatabase.database;
    final orderCol =
        sortBy == NoteSortBy.createdAt ? 'created_at' : 'updated_at';
    final trimmed = query.trim();

    final rows = trimmed.isEmpty
        ? await db.query(DbTables.notes, orderBy: '$orderCol DESC')
        : await db.query(
            DbTables.notes,
            where: 'title LIKE ? OR body LIKE ?',
            whereArgs: ['%$trimmed%', '%$trimmed%'],
            orderBy: '$orderCol DESC',
          );
    return rows.map(NoteModel.fromMap).toList();
  }

  Future<void> insert(NoteModel model) async {
    final db = await _appDatabase.database;
    await db.insert(DbTables.notes, model.toMap());
    await _appDatabase.logActivity(
      entityType: 'note',
      entityId: model.id,
      action: 'created',
      title: 'ملاحظة: ${model.title}',
      subtitle: 'الملاحظات',
    );
  }

  Future<void> update(NoteModel model) async {
    final db = await _appDatabase.database;
    await db.update(
      DbTables.notes,
      model.toMap(),
      where: 'id = ?',
      whereArgs: [model.id],
    );
    await _appDatabase.logActivity(
      entityType: 'note',
      entityId: model.id,
      action: 'updated',
      title: 'تحديث ملاحظة: ${model.title}',
      subtitle: 'الملاحظات',
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDatabase.database;
    await db.delete(DbTables.notes, where: 'id = ?', whereArgs: [id]);
  }
}
