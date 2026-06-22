// ════════════════════════════════════════════════════
//  app_colors.dart
//  كل ألوان التطبيق - Light Mode و Dark Mode
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';

class AppColors {
  // ─── Brand Colors ───
  static const Color primary = Color(0xFF4361EE);
  static const Color primaryDark = Color(0xFF3A0CA3);
  static const Color primaryLight = Color(0xFFEEF2FF);
  static const Color secondary = Color(0xFF4CC9F0);
  static const Color accent = Color(0xFFF72585);

  // ─── Light Mode ───
  static const Color bgLight = Color(0xFFF0F4FF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondLight = Color(0xFF6C757D);
  static const Color borderLight = Color(0xFFE9ECEF);

  // ─── Dark Mode ───
  static const Color bgDark = Color(0xFF0F0E1A);
  static const Color surfaceDark = Color(0xFF1A1930);
  static const Color cardDark = Color(0xFF1E1D35);
  static const Color textPrimaryDark = Color(0xFFF0F0FF);
  static const Color textSecondDark = Color(0xFFADB5BD);
  static const Color borderDark = Color(0xFF2D2B52);

  // ─── Status Colors ───
  static const Color success = Color(0xFF2DC653);
  static const Color warning = Color(0xFFFFB703);
  static const Color error = Color(0xFFEF233C);
  static const Color info = Color(0xFF4CC9F0);

  // ─── Subject Colors (8 ألوان مختلفة للمواد) ───
  static const List<Color> subjectColors = [
    Color(0xFF4361EE),
    Color(0xFF7209B7),
    Color(0xFFF72585),
    Color(0xFFFF6B35),
    Color(0xFF2DC653),
    Color(0xFF4CC9F0),
    Color(0xFFFFB703),
    Color(0xFF3A0CA3),
  ];

  // ─── Grade Color (بناءً على حرف التقدير من الـ Backend) ───
  static Color gradeColor(String grade) {
    switch (grade) {
      case 'A+':
        return success;
      case 'A':
        return primary;
      case 'B':
        return info;
      case 'C':
        return warning;
      case 'D':
        return const Color(0xFFFF6B35);
      default:
        return error; // F
    }
  }

  // ─── Arabic Grade Label ───
  static String gradeLabel(String grade) {
    switch (grade) {
      case 'A+':
        return 'ممتاز+';
      case 'A':
        return 'ممتاز';
      case 'B':
        return 'جيد جداً';
      case 'C':
        return 'جيد';
      case 'D':
        return 'مقبول';
      default:
        return 'راسب';
    }
  }
}
