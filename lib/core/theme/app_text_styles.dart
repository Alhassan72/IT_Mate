import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract final class AppTextStyles {
  static const String arabicFont = 'IBM Plex Sans Arabic';
  static const String monoFont = 'IBM Plex Mono';

  static TextStyle get displayLg => TextStyle(
        fontSize: 26.sp,
        fontWeight: FontWeight.w700,
        height: 1.3,
      );

  static TextStyle get headlineLg => TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        height: 1.35,
      );

  static TextStyle get headlineMd => TextStyle(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  static TextStyle get titleMd => TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        height: 1.45,
      );

  static TextStyle get bodyLg => TextStyle(
        fontSize: 15.sp,
        fontWeight: FontWeight.w400,
        height: 1.55,
      );

  static TextStyle get bodyMd => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  static TextStyle get labelLg => TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        height: 1.4,
      );

  static TextStyle get labelMd => TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        height: 1.35,
      );

  static TextStyle get labelSm => TextStyle(
        fontSize: 11.sp,
        fontWeight: FontWeight.w500,
        height: 1.25,
      );

  static TextStyle get monoMd => TextStyle(
        fontFamily: monoFont,
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        height: 1.4,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle get monoLg => TextStyle(
        fontFamily: monoFont,
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        height: 1.25,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
