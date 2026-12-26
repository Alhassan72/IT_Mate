import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/problems_cubit.dart';
import '../cubit/problems_state.dart';
import 'problem_card.dart';

class ProblemsCategoryChips extends StatelessWidget {
  const ProblemsCategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProblemsCubit, ProblemsState>(
      buildWhen: (p, c) =>
          p.categories != c.categories ||
          p.selectedCategoryId != c.selectedCategoryId,
      builder: (context, state) {
        final cubit = context.read<ProblemsCubit>();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppCategoryChip(
                label: AppStrings.all,
                isSelected: state.selectedCategoryId == null,
                onTap: () => cubit.loadProblems(clearCategory: true),
              ),
              for (final c in state.categories) ...[
                SizedBox(width: 8.w),
                AppCategoryChip(
                  label: c.name,
                  isSelected: state.selectedCategoryId == c.id,
                  onTap: () => cubit.loadProblems(categoryId: c.id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class ProblemsListBody extends StatelessWidget {
  const ProblemsListBody({
    super.key,
    required this.onAdd,
    required this.onOpenDetails,
  });

  final VoidCallback onAdd;
  final ValueChanged<String> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProblemsCubit, ProblemsState>(
      builder: (context, state) {
        if (state.status == ProblemsStatus.loading) return const AppLoadingState();
        if (state.status == ProblemsStatus.error) {
          return AppErrorState(
            message: state.errorMessage ?? 'حدث خطأ',
            onRetry: () => context.read<ProblemsCubit>().loadProblems(),
          );
        }
        if (state.problems.isEmpty) {
          return AppEmptyState(
            icon: Icons.build_circle_outlined,
            title: 'لا توجد مشكلات موثقة',
            subtitle: 'ابدأ ببناء قاعدة المعرفة الخاصة بك بخطوات وصور.',
            actionLabel: AppStrings.addProblem,
            onAction: onAdd,
          );
        }
        return ListView.separated(
          padding: EdgeInsets.only(bottom: 90.h),
          itemCount: state.problems.length,
          separatorBuilder: (_, _) => SizedBox(height: 12.h),
          itemBuilder: (_, i) => ProblemCard(
            problem: state.problems[i],
            onTap: () => onOpenDetails(state.problems[i].id),
          ),
        );
      },
    );
  }
}
