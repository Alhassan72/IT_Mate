import 'package:equatable/equatable.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/notes_repository.dart';

enum NotesStatus { initial, loading, loaded, error }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.query = '',
    this.sortBy = NoteSortBy.updatedAt,
    this.errorMessage,
  });

  final NotesStatus status;
  final List<NoteEntity> notes;
  final String query;
  final NoteSortBy sortBy;
  final String? errorMessage;

  NotesState copyWith({
    NotesStatus? status,
    List<NoteEntity>? notes,
    String? query,
    NoteSortBy? sortBy,
    String? errorMessage,
  }) {
    return NotesState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      query: query ?? this.query,
      sortBy: sortBy ?? this.sortBy,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, notes, query, sortBy, errorMessage];
}
