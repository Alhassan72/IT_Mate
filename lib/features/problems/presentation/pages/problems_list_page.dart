import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/security/clipboard_service.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/repositories/problems_repository.dart';
import '../cubit/problems_cubit.dart';
import '../cubit/problems_state.dart';
import '../widgets/problems_list_sections.dart';
import 'problem_details_page.dart';
import 'problem_form_page.dart';

class ProblemsListPage extends StatelessWidget {
  const ProblemsListPage({
    super.key,
    required this.imageStorage,
    required this.clipboardService,
  });

  final ImageStorageService imageStorage;
  final ClipboardService clipboardService;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: AppFab(onPressed: () => _openForm(context)),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              SizedBox(height: 12.h),
              BlocBuilder<ProblemsCubit, ProblemsState>(
                buildWhen: (p, c) => p.problems.length != c.problems.length,
                builder: (context, state) => AppHeader(
                  title: 'المشكلات والحلول',
                  subtitle: '${state.problems.length} مشكلة موثقة بخطوات عملية',
                  trailing: AppPrimaryButton(
                    label: AppStrings.addProblem,
                    icon: Icons.add_rounded,
                    expanded: false,
                    height: 38,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    onPressed: () => _openForm(context),
                  ),
                ),
              ),
              SizedBox(height: 14.h),
              BlocBuilder<ProblemsCubit, ProblemsState>(
                buildWhen: (p, c) => p.sortBy != c.sortBy,
                builder: (context, state) => AppSearchBar(
                  hint: 'ابحث عن مشكلة أو وسم أو تصنيف...',
                  onChanged: (q) => context.read<ProblemsCubit>().loadProblems(query: q),
                  onFilterTap: () => _pickSort(context, state.sortBy),
                ),
              ),
              SizedBox(height: 12.h),
              const ProblemsCategoryChips(),
              SizedBox(height: 14.h),
              Expanded(
                child: ProblemsListBody(
                  onAdd: () => _openForm(context),
                  onOpenDetails: (id) => _openDetails(context, id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openForm(BuildContext context) {
    final cubit = context.read<ProblemsCubit>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ProblemFormPage(imageStorage: imageStorage),
      ),
    ));
  }

  Future<void> _openDetails(BuildContext context, String id) async {
    final cubit = context.read<ProblemsCubit>();
    final full = await cubit.getDetails(id);
    if (full == null || !context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: ProblemDetailsPage(
          problem: full,
          imageStorage: imageStorage,
          clipboardService: clipboardService,
        ),
      ),
    ));
  }

  Future<void> _pickSort(BuildContext context, ProblemSortBy current) async {
    final cubit = context.read<ProblemsCubit>();
    final selected = await AppSortSheet.show<ProblemSortBy>(
      context,
      current: current,
      options: const [
        SortOption(value: ProblemSortBy.updatedAt, label: 'الترتيب حسب آخر تعديل'),
        SortOption(value: ProblemSortBy.createdAt, label: 'الترتيب حسب تاريخ الإنشاء'),
      ],
    );
    if (selected != null) cubit.loadProblems(sortBy: selected);
  }
}
