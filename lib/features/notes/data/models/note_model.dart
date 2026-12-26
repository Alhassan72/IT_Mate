import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/note_entity.dart';

class NoteModel extends NoteEntity {
  const NoteModel({
    required super.id,
    required super.title,
    required super.body,
    required super.createdAt,
    required super.updatedAt,
  });

  factory NoteModel.fromEntity(NoteEntity entity) => NoteModel(
        id: entity.id,
        title: entity.title,
        body: entity.body,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  factory NoteModel.fromMap(Map<String, dynamic> map) => NoteModel(
        id: map['id'] as String,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: DateFormatter.parseIso(map['created_at'] as String?),
        updatedAt: DateFormatter.parseIso(map['updated_at'] as String?),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
