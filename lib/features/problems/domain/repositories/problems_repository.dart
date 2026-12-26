import '../../../../core/utils/result.dart';
import '../entities/problem_entities.dart';

enum ProblemSortBy { updatedAt, createdAt }

abstract class ProblemsRepository {
  Future<Result<List<ProblemCategoryEntity>>> getCategories();
  Future<Result<ProblemCategoryEntity>> saveCategory(ProblemCategoryEntity category);
  Future<Result<void>> deleteCategory(String id);

  Future<Result<List<ProblemEntity>>> getProblems({
    String query = '',
    String? categoryId,
    ProblemSortBy sortBy = ProblemSortBy.updatedAt,
  });
  Future<Result<ProblemEntity>> getProblemDetails(String id);
  Future<Result<ProblemEntity>> saveProblem(ProblemEntity problem, {required bool isNew});
  Future<Result<void>> deleteProblem(String id);
  Future<Result<void>> markOpened(String id);
}
