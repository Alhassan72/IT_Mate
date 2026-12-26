import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/problem_entities.dart';
import '../../domain/repositories/problems_repository.dart';
import 'problems_state.dart';

class ProblemsCubit extends Cubit<ProblemsState> {
  ProblemsCubit(this._repository, {this.onDataChanged})
      : super(const ProblemsState());

  final ProblemsRepository _repository;
  final void Function()? onDataChanged;

  Future<void> init() async {
    await loadCategories();
    await loadProblems();
  }

  Future<void> loadCategories() async {
    final res = await _repository.getCategories();
    res.when(
      success: (cats) => emit(state.copyWith(categories: cats)),
      failure: (_) {},
    );
  }

  Future<void> loadProblems({
    String? query,
    String? categoryId,
    bool clearCategory = false,
    ProblemSortBy? sortBy,
  }) async {
    final q = query ?? state.query;
    final cat = clearCategory ? null : (categoryId ?? state.selectedCategoryId);
    final sort = sortBy ?? state.sortBy;
    emit(state.copyWith(
      status: ProblemsStatus.loading,
      query: q,
      selectedCategoryId: cat,
      clearCategory: cat == null,
      sortBy: sort,
    ));

    final res = await _repository.getProblems(
      query: q,
      categoryId: cat,
      sortBy: sort,
    );
    res.when(
      success: (list) => emit(
        state.copyWith(status: ProblemsStatus.loaded, problems: list),
      ),
      failure: (f) => emit(
        state.copyWith(status: ProblemsStatus.error, errorMessage: f.message),
      ),
    );
  }

  Future<ProblemEntity?> getDetails(String id) async {
    await _repository.markOpened(id);
    final res = await _repository.getProblemDetails(id);
    return res.when(success: (p) => p, failure: (_) => null);
  }

  Future<bool> saveProblem(ProblemEntity problem, {required bool isNew}) async {
    final res = await _repository.saveProblem(problem, isNew: isNew);
    return res.when(
      success: (_) {
        loadProblems();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<bool> deleteProblem(String id) async {
    final res = await _repository.deleteProblem(id);
    return res.when(
      success: (_) {
        loadProblems();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<String?> saveCategory(ProblemCategoryEntity category) async {
    final res = await _repository.saveCategory(category);
    return res.when(
      success: (_) {
        loadCategories();
        loadProblems();
        return null;
      },
      failure: (f) => f.message,
    );
  }

  Future<String?> deleteCategory(String id) async {
    final res = await _repository.deleteCategory(id);
    return res.when(
      success: (_) {
        loadCategories();
        return null;
      },
      failure: (f) => f.message,
    );
  }
}
