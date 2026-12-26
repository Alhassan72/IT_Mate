import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_card.dart';
import 'note_form_page.dart';

class NotesListPage extends StatelessWidget {
  const NotesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBackAppBar(
        title: AppStrings.notes,
        actions: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 12.w),
            child: AppPrimaryButton(
              label: AppStrings.addNote,
              icon: Icons.add_rounded,
              expanded: false,
              height: 38,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              onPressed: () => _openForm(context),
            ),
          ),
        ],
      ),
      floatingActionButton: AppFab(onPressed: () => _openForm(context)),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            BlocBuilder<NotesCubit, NotesState>(
              buildWhen: (p, c) => p.sortBy != c.sortBy,
              builder: (context, state) => AppSearchBar(
                hint: 'ابحث في عنوان أو محتوى الملاحظة...',
                onChanged: (q) => context.read<NotesCubit>().loadNotes(query: q),
                onFilterTap: () => _pickSort(context, state.sortBy),
              ),
            ),
            SizedBox(height: 14.h),
            Expanded(child: _NotesBody(onOpenForm: (n) => _openForm(context, existing: n))),
          ],
        ),
      ),
    );
  }

  void _openForm(BuildContext context, {NoteEntity? existing}) {
    final cubit = context.read<NotesCubit>();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: cubit, child: NoteFormPage(existing: existing)),
    ));
  }

  Future<void> _pickSort(BuildContext context, NoteSortBy current) async {
    final cubit = context.read<NotesCubit>();
    final selected = await AppSortSheet.show<NoteSortBy>(
      context,
      current: current,
      options: const [
        SortOption(value: NoteSortBy.updatedAt, label: 'الترتيب حسب آخر تعديل'),
        SortOption(value: NoteSortBy.createdAt, label: 'الترتيب حسب تاريخ الإنشاء'),
      ],
    );
    if (selected != null) cubit.loadNotes(sortBy: selected);
  }
}

class _NotesBody extends StatelessWidget {
  const _NotesBody({required this.onOpenForm});
  final ValueChanged<NoteEntity?> onOpenForm;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotesCubit, NotesState>(
      builder: (context, state) {
        if (state.status == NotesStatus.loading) return const AppLoadingState();
        if (state.status == NotesStatus.error) {
          return AppErrorState(message: state.errorMessage ?? 'حدث خطأ', onRetry: () => context.read<NotesCubit>().loadNotes());
        }
        if (state.notes.isEmpty) {
          return AppEmptyState(
            icon: Icons.sticky_note_2_outlined,
            title: 'لا توجد ملاحظات بعد',
            subtitle: 'احفظ معلومات العمل والأوامر السريعة هنا.',
            actionLabel: AppStrings.addNote,
            onAction: () => onOpenForm(null),
          );
        }
        return ListView.separated(
          padding: EdgeInsets.only(bottom: 90.h),
          itemCount: state.notes.length,
          separatorBuilder: (_, _) => SizedBox(height: 12.h),
          itemBuilder: (_, i) => NoteCard(note: state.notes[i], onTap: () => onOpenForm(state.notes[i])),
        );
      },
    );
  }
}
