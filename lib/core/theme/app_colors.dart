import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand Colors
  static const Color navy = Color(0xFF172B4D);
  static const Color blue = Color(0xFF3478F6);
  static const Color secondaryLight = Color(0xFF0055C7);
  static const Color secondaryContainerLight = Color(0xFFEBF2FF);
  static const Color onSecondaryContainerLight = Color(0xFF002C6F);
  static const Color primaryContainerLight = Color(0xFFD7E2FF);
  static const Color onPrimaryContainerLight = Color(0xFF041B3C);

  // Semantic Colors
  static const Color success = Color(0xFF16A34A);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF166534);
  static const Color warning = Color(0xFFEA580C);
  static const Color warningContainer = Color(0xFFFFEDD5);
  static const Color onWarningContainer = Color(0xFF9A3412);
  static const Color errorLight = Color(0xFFBA1A1A);
  static const Color errorContainerLight = Color(0xFFFFDAD6);
  static const Color onErrorContainerLight = Color(0xFF93000A);

  // Light Surfaces & Text
  static const Color bgLight = Color(0xFFF5F7FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color surfaceLowLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFEFF2F6);
  static const Color surfaceHighLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF1E293B);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color outlineLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Dark Palette
  static const Color bgDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color surfaceDark = Color(0xFF273549);
  static const Color surfaceHighDark = Color(0xFF334155);
  static const Color primaryDark = Color(0xFFB4C7F1);
  static const Color secondaryDark = Color(0xFF86A9FF);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF334155);
  static const Color errorDark = Color(0xFFFFB4AB);
  static const Color errorContainerDark = Color(0xFF93000A);

  // Device & Category Tints
  static const Color desktopTint = Color(0xFFEBF2FF);
  static const Color desktopIcon = Color(0xFF1E40AF);
  static const Color laptopTint = Color(0xFFDCFCE7);
  static const Color laptopIcon = Color(0xFF16A34A);
  static const Color printerTint = Color(0xFFE0F2FE);
  static const Color printerIcon = Color(0xFF0284C7);
  static const Color scannerTint = Color(0xFFFFEDD5);
  static const Color scannerIcon = Color(0xFFEA580C);

  // Annotation Palette
  static const List<Color> annotationColors = [
    Color(0xFFEA580C),
    Color(0xFF3478F6),
    Color(0xFF16A34A),
    Color(0xFF172B4D),
    Color(0xFFEF4444),
  ];

  static Color fromHex(String hex, {Color fallback = blue}) {
    final cleaned = hex.replaceAll('#', '');
    if (cleaned.length == 6) {
      return Color(int.tryParse('FF$cleaned', radix: 16) ?? fallback.toARGB32());
    }
    return fallback;
  }
}
