import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/note_entity.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
  });

  final NoteEntity note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.all(14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(note.title, style: AppTextStyles.titleMd, maxLines: 1),
          SizedBox(height: 6.h),
          AppText(note.body, style: AppTextStyles.bodyMd, color: muted, maxLines: 2),
          SizedBox(height: 12.h),
          Row(
            children: [
              AppText('أضيفت: ${DateFormatter.formatFull(note.createdAt)}', style: AppTextStyles.labelSm, color: muted),
              const Spacer(),
              AppText(
                'آخر تعديل: ${DateFormatter.formatShort(note.updatedAt)}',
                style: AppTextStyles.labelSm,
                color: AppColors.blue,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
