import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/problem_entities.dart';

class StepImageAttachmentCard extends StatelessWidget {
  const StepImageAttachmentCard({
    super.key,
    required this.image,
    required this.onAnnotate,
    required this.onDelete,
  });

  final StepImageEntity image;
  final VoidCallback onAnnotate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final file = File(image.displayPath);
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.image_outlined, size: 18.sp, color: AppColors.blue),
              SizedBox(width: 6.w),
              Expanded(
                child: AppText(
                  image.isAnnotated ? 'صورة توضيحية (محددة)' : 'صورة مرفقة',
                  style: AppTextStyles.labelMd,
                  color: AppColors.blue,
                  maxLines: 1,
                ),
              ),
              AppActionButton(
                label: 'تعديل التحديد',
                icon: Icons.edit_outlined,
                backgroundColor: AppColors.secondaryContainerLight,
                foregroundColor: AppColors.navy,
                height: 34,
                onTap: onAnnotate,
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.errorLight),
                onPressed: onDelete,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: file.existsSync()
                ? Image.file(file, height: 180.h, width: double.infinity, fit: BoxFit.cover)
                : Container(height: 120.h, color: Colors.black12, child: const Center(child: Text('ملف الصورة غير موجود'))),
          ),
        ],
      ),
    );
  }
}
