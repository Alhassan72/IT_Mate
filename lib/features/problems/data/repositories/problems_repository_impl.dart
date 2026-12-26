import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/problem_entities.dart';
import '../../domain/repositories/problems_repository.dart';
import '../data_sources/problems_local_datasource.dart';

class ProblemsRepositoryImpl implements ProblemsRepository {
  ProblemsRepositoryImpl(this._local);
  final ProblemsLocalDataSource _local;

  @override
  Future<Result<List<ProblemCategoryEntity>>> getCategories() async {
    try {
      return Success(await _local.getCategories());
    } catch (_) {
      return const Err(DatabaseFailure('تعذر تحميل التصنيفات'));
    }
  }

  @override
  Future<Result<ProblemCategoryEntity>> saveCategory(ProblemCategoryEntity c) async {
    try {
      await _local.upsertCategory(c);
      return Success(c);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حفظ التصنيف (ربما الاسم مكرر)'));
    }
  }

  @override
  Future<Result<void>> deleteCategory(String id) async {
    try {
      await _local.deleteCategory(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure('لا يمكن حذف تصنيف مرتبط بمشكلات حالية'));
    }
  }

  @override
  Future<Result<List<ProblemEntity>>> getProblems({
    String query = '',
    String? categoryId,
    ProblemSortBy sortBy = ProblemSortBy.updatedAt,
  }) async {
    try {
      return Success(await _local.getProblems(query: query, categoryId: categoryId, sortBy: sortBy));
    } catch (_) {
      return const Err(DatabaseFailure('تعذر تحميل المشكلات'));
    }
  }

  @override
  Future<Result<ProblemEntity>> getProblemDetails(String id) async {
    try {
      return Success(await _local.getProblemDetails(id));
    } catch (_) {
      return const Err(DatabaseFailure('تعذر فتح تفاصيل المشكلة'));
    }
  }

  @override
  Future<Result<ProblemEntity>> saveProblem(ProblemEntity problem, {required bool isNew}) async {
    try {
      await _local.saveProblem(problem, isNew: isNew);
      return Success(problem);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حفظ المشكلة وخطوات الحل'));
    }
  }

  @override
  Future<Result<void>> deleteProblem(String id) async {
    try {
      await _local.deleteProblem(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حذف المشكلة'));
    }
  }

  @override
  Future<Result<void>> markOpened(String id) async {
    try {
      await _local.markOpened(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure());
    }
  }
}
