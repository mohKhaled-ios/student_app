// ════════════════════════════════════════════════════
//  theme_cubit.dart
//  يتحكم في Light/Dark Mode
//  يحفظ الاختيار في Hive عشان يتذكره بعد إغلاق التطبيق
// ════════════════════════════════════════════════════

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:student_app/data/datasources/local/local_datasource.dart';

// class ThemeCubit extends Cubit<ThemeMode> {
//   final LocalDatasource _local;

//   ThemeCubit(this._local)
//       : super(
//           // نقرأ التفضيل المحفوظ عند بدء التطبيق
//           ThemeMode.light,
//         ) {
//     _loadTheme();
//   }

//   void _loadTheme() {
//     final isDark = _local.isDarkMode;
//     emit(isDark ? ThemeMode.dark : ThemeMode.light);
//   }

//   void toggleTheme() {
//     final isDark = state == ThemeMode.light;
//     _local.setDarkMode(isDark);
//     emit(isDark ? ThemeMode.dark : ThemeMode.light);
//   }

//   bool get isDark => state == ThemeMode.dark;
// }
// ════════════════════════════════════════════════════
//  theme_cubit.dart
//  يتحكم في Light/Dark Mode
//  يحفظ الاختيار في Hive عشان يتذكره بعد إغلاق التطبيق
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:student_app/data/datasources/local/local_datasource.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  final LocalDatasource _local;

  ThemeCubit(this._local)
    : super(
        // نقرأ التفضيل المحفوظ عند بدء التطبيق
        ThemeMode.light,
      );

  void loadTheme() {
    final isDark = _local.isDarkMode;
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleTheme() {
    final isDark = state == ThemeMode.light;
    _local.setDarkMode(isDark);
    emit(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  bool get isDark => state == ThemeMode.dark;
}
