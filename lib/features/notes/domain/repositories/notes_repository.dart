import '../../../../core/utils/result.dart';
import '../entities/note_entity.dart';

enum NoteSortBy { updatedAt, createdAt }

abstract class NotesRepository {
  Future<Result<List<NoteEntity>>> getNotes({
    String query = '',
    NoteSortBy sortBy = NoteSortBy.updatedAt,
  });
  Future<Result<NoteEntity>> saveNote(NoteEntity note, {required bool isNew});
  Future<Result<void>> deleteNote(String id);
}
