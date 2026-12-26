import 'package:equatable/equatable.dart';
import '../../domain/entities/problem_entities.dart';
import '../../domain/repositories/problems_repository.dart';

enum ProblemsStatus { initial, loading, loaded, error }

class ProblemsState extends Equatable {
  const ProblemsState({
    this.status = ProblemsStatus.initial,
    this.problems = const [],
    this.categories = const [],
    this.query = '',
    this.selectedCategoryId,
    this.sortBy = ProblemSortBy.updatedAt,
    this.errorMessage,
  });

  final ProblemsStatus status;
  final List<ProblemEntity> problems;
  final List<ProblemCategoryEntity> categories;
  final String query;
  final String? selectedCategoryId;
  final ProblemSortBy sortBy;
  final String? errorMessage;

  ProblemsState copyWith({
    ProblemsStatus? status,
    List<ProblemEntity>? problems,
    List<ProblemCategoryEntity>? categories,
    String? query,
    String? selectedCategoryId,
    bool clearCategory = false,
    ProblemSortBy? sortBy,
    String? errorMessage,
  }) {
    return ProblemsState(
      status: status ?? this.status,
      problems: problems ?? this.problems,
      categories: categories ?? this.categories,
      query: query ?? this.query,
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      sortBy: sortBy ?? this.sortBy,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        problems,
        categories,
        query,
        selectedCategoryId,
        sortBy,
        errorMessage,
      ];
}
