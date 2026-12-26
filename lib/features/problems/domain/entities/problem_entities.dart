import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ProblemCategoryEntity extends Equatable {
  const ProblemCategoryEntity({
    required this.id,
    required this.name,
    required this.colorHex,
    this.isDefault = false,
  });

  final String id;
  final String name;
  final String colorHex;
  final bool isDefault;

  Color get color => AppColors.fromHex(colorHex);
  Color get tintColor => color.withValues(alpha: 0.14);

  @override
  List<Object?> get props => [id, name, colorHex, isDefault];
}

class StepImageEntity extends Equatable {
  const StepImageEntity({
    required this.id,
    required this.stepId,
    required this.originalPath,
    this.annotatedPath,
    this.annotationsJson,
    this.sortOrder = 0,
  });

  final String id;
  final String stepId;
  final String originalPath;
  final String? annotatedPath;
  final String? annotationsJson;
  final int sortOrder;

  String get displayPath =>
      (annotatedPath != null && annotatedPath!.isNotEmpty)
          ? annotatedPath!
          : originalPath;

  bool get isAnnotated => annotatedPath != null && annotatedPath!.isNotEmpty;

  StepImageEntity copyWith({
    String? annotatedPath,
    String? annotationsJson,
    int? sortOrder,
  }) {
    return StepImageEntity(
      id: id,
      stepId: stepId,
      originalPath: originalPath,
      annotatedPath: annotatedPath ?? this.annotatedPath,
      annotationsJson: annotationsJson ?? this.annotationsJson,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [id, stepId, originalPath, annotatedPath, sortOrder];
}

class ProblemStepEntity extends Equatable {
  const ProblemStepEntity({
    required this.id,
    required this.problemId,
    required this.stepOrder,
    this.title,
    this.description = '',
    this.notes,
    this.images = const [],
  });

  final String id;
  final String problemId;
  final int stepOrder;
  final String? title;
  final String description;
  final String? notes;
  final List<StepImageEntity> images;

  ProblemStepEntity copyWith({
    int? stepOrder,
    String? title,
    String? description,
    String? notes,
    List<StepImageEntity>? images,
  }) {
    return ProblemStepEntity(
      id: id,
      problemId: problemId,
      stepOrder: stepOrder ?? this.stepOrder,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      images: images ?? this.images,
    );
  }

  @override
  List<Object?> get props => [id, problemId, stepOrder, title, description, notes, images];
}

class ProblemEntity extends Equatable {
  const ProblemEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.categoryName,
    required this.categoryColorHex,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.stepsCount = 0,
    this.steps = const [],
    this.lastOpenedAt,
  });

  final String id;
  final String title;
  final String description;
  final String categoryId;
  final String categoryName;
  final String categoryColorHex;
  final List<String> tags;
  final int stepsCount;
  final List<ProblemStepEntity> steps;
  final DateTime? lastOpenedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Color get categoryColor => AppColors.fromHex(categoryColorHex);
  Color get categoryTint => categoryColor.withValues(alpha: 0.14);

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        categoryId,
        tags,
        stepsCount,
        steps,
        updatedAt,
      ];
}
