import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import '../data_sources/notes_local_datasource.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._local);
  final NotesLocalDataSource _local;

  @override
  Future<Result<List<NoteEntity>>> getNotes({
    String query = '',
    NoteSortBy sortBy = NoteSortBy.updatedAt,
  }) async {
    try {
      final list = await _local.getNotes(query: query, sortBy: sortBy);
      return Success(list);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر تحميل الملاحظات'));
    }
  }

  @override
  Future<Result<NoteEntity>> saveNote(
    NoteEntity note, {
    required bool isNew,
  }) async {
    try {
      final model = NoteModel.fromEntity(note);
      if (isNew) {
        await _local.insert(model);
      } else {
        await _local.update(model);
      }
      return Success(model);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حفظ الملاحظة'));
    }
  }

  @override
  Future<Result<void>> deleteNote(String id) async {
    try {
      await _local.delete(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حذف الملاحظة'));
    }
  }
}
