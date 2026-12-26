import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this._repository, {this.onDataChanged})
      : super(const NotesState());

  final NotesRepository _repository;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  Future<void> loadNotes({String? query, NoteSortBy? sortBy}) async {
    final nextQuery = query ?? state.query;
    final nextSort = sortBy ?? state.sortBy;
    emit(state.copyWith(
      status: NotesStatus.loading,
      query: nextQuery,
      sortBy: nextSort,
    ));

    final result = await _repository.getNotes(
      query: nextQuery,
      sortBy: nextSort,
    );
    result.when(
      success: (list) => emit(
        state.copyWith(status: NotesStatus.loaded, notes: list),
      ),
      failure: (f) => emit(
        state.copyWith(status: NotesStatus.error, errorMessage: f.message),
      ),
    );
  }

  Future<bool> saveNote({
    NoteEntity? existing,
    required String title,
    required String body,
  }) async {
    final now = DateTime.now();
    final entity = existing != null
        ? existing.copyWith(title: title.trim(), body: body.trim(), updatedAt: now)
        : NoteEntity(
            id: _uuid.v4(),
            title: title.trim(),
            body: body.trim(),
            createdAt: now,
            updatedAt: now,
          );

    final result = await _repository.saveNote(entity, isNew: existing == null);
    return result.when(
      success: (_) {
        loadNotes();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<bool> deleteNote(String id) async {
    final result = await _repository.deleteNote(id);
    return result.when(
      success: (_) {
        loadNotes();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }
}
