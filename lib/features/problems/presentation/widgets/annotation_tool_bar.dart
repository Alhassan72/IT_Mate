import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/widgets.dart';
import 'annotation_models.dart';

class AnnotationToolBar extends StatelessWidget {
  const AnnotationToolBar({
    super.key,
    required this.selectedColor,
    required this.selectedTool,
    required this.onColorChanged,
    required this.onToolChanged,
  });

  final Color selectedColor;
  final AnnotationTool selectedTool;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<AnnotationTool> onToolChanged;

  static const _tools = [
    (AnnotationTool.freehand, Icons.draw_rounded, 'رسم حر'),
    (AnnotationTool.arrow, Icons.north_east_rounded, 'سهم'),
    (AnnotationTool.rect, Icons.crop_square_rounded, 'مستطيل'),
    (AnnotationTool.circle, Icons.circle_outlined, 'دائرة'),
    (AnnotationTool.highlight, Icons.border_color_rounded, 'تظليل'),
    (AnnotationTool.text, Icons.title_rounded, 'نص'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.navy,
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 14.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in AppColors.annotationColors)
                  GestureDetector(
                    onTap: () => onColorChanged(c),
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 6.w),
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selectedColor == c ? Colors.white : Colors.white24,
                          width: selectedColor == c ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final t in _tools)
                  GestureDetector(
                    onTap: () => onToolChanged(t.$1),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: selectedTool == t.$1 ? AppColors.blue : Colors.transparent,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Column(
                        children: [
                          Icon(t.$2, color: Colors.white, size: 20.sp),
                          AppText(t.$3, style: AppTextStyles.labelSm, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
