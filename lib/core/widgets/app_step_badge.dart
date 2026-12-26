import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppStepBadge extends StatelessWidget {
  const AppStepBadge({super.key, required this.number, this.radius = 13});

  final int number;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius.r,
      backgroundColor: AppColors.navy,
      child: Text(
        '$number',
        style: AppTextStyles.labelSm.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
