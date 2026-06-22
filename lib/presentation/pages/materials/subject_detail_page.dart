// // ════════════════════════════════════════════════════
// //  subject_detail_page.dart
// //  صفحة تفاصيل المادة - تعرض كل ما يخص المادة
// // ════════════════════════════════════════════════════

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:student_app/core/theme/app_colors.dart';
// import 'package:student_app/data/models/subject_model.dart';
// import 'package:student_app/data/models/grade_model.dart';
// import 'package:student_app/data/models/exam_model.dart';

// import 'package:student_app/presentation/cubits/grades/grades_cubit.dart';
// import 'package:student_app/presentation/cubits/exams/exams_cubit.dart';
// import 'package:student_app/presentation/widgets/app_widgets.dart';

// class SubjectDetailPage extends StatefulWidget {
//   final SubjectModel subject;

//   const SubjectDetailPage({super.key, required this.subject});

//   @override
//   State<SubjectDetailPage> createState() => _SubjectDetailPageState();
// }

// class _SubjectDetailPageState extends State<SubjectDetailPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//     _loadData();
//   }

//   void _loadData() {
//     context.read<GradesCubit>().loadGrades(subjectId: widget.subject.id);
//     context.read<ExamsCubit>().loadExams(subjectId: widget.subject.id);
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final color = AppColors.subjectColors[widget.subject.colorIndex];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           widget.subject.name,
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         bottom: TabBar(
//           controller: _tabController,
//           labelStyle: GoogleFonts.cairo(
//               fontWeight: FontWeight.w700, fontSize: 13),
//           unselectedLabelStyle: GoogleFonts.cairo(fontSize: 13),
//           indicatorColor: color,
//           labelColor: color,
//           unselectedLabelColor: isDark
//               ? AppColors.textSecondDark
//               : AppColors.textSecondLight,
//           tabs: const [
//             Tab(icon: Icon(Icons.grade_rounded), text: 'الدرجات'),
//             Tab(icon: Icon(Icons.edit_note_rounded), text: 'الامتحانات'),
//             Tab(icon: Icon(Icons.folder_rounded), text: 'المواد'),
//           ],
//         ),
//       ),
//       body: MultiBlocProvider(
//         providers: [
//           BlocProvider<GradesCubit>.value(
//             value: context.read<GradesCubit>(),
//           ),
//           BlocProvider<ExamsCubit>.value(
//             value: context.read<ExamsCubit>(),
//           ),
//         ],
//         child: TabBarView(
//           controller: _tabController,
//           children: [
//             // ── Grades Tab ──
//             _GradesTab(subjectId: widget.subject.id, color: color),

//             // ── Exams Tab ──
//             _ExamsTab(subjectId: widget.subject.id, color: color),

//             // ── Materials Tab ──
//             _MaterialsTab(subjectId: widget.subject.id, color: color),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ══════════════════════════════════════
// //  Grades Tab
// // ══════════════════════════════════════
// class _GradesTab extends StatelessWidget {
//   final String subjectId;
//   final Color color;

//   const _GradesTab({required this.subjectId, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<GradesCubit, GradesState>(
//       builder: (context, state) {
//         if (state is GradesLoading) {
//           return ListView(
//             padding: const EdgeInsets.all(16),
//             children: const [
//               ShimmerCard(height: 80),
//               ShimmerCard(height: 80),
//               ShimmerCard(height: 80),
//             ],
//           );
//         }

//         if (state is GradesError) {
//           return AppErrorWidget(
//             message: state.message,
//             onRetry: () => context
//                 .read<GradesCubit>()
//                 .loadGrades(subjectId: subjectId, refresh: true),
//           );
//         }

//         if (state is! GradesLoaded) {
//           return const EmptyState(
//             icon: Icons.grade_outlined,
//             title: 'لا توجد درجات',
//             subtitle: 'لم يتم تسجيل درجات لهذه المادة بعد',
//           );
//         }

//         final grades = state.grades
//             .where((g) => g.subjectId == subjectId)
//             .toList();

//         if (grades.isEmpty) {
//           return const EmptyState(
//             icon: Icons.grade_outlined,
//             title: 'لا توجد درجات',
//             subtitle: 'لم يتم تسجيل درجات لهذه المادة بعد',
//           );
//         }

//         // Calculate average for this subject
//         final avg = grades.isEmpty
//             ? 0.0
//             : grades.map((g) => g.percentage).reduce((a, b) => a + b) /
//                 grades.length;

//         return ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             // Subject Average
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [color, color.withOpacity(0.7)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'متوسط المادة',
//                           style: GoogleFonts.cairo(
//                             color: Colors.white.withOpacity(0.8),
//                             fontSize: 14,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           '${avg.toStringAsFixed(1)}%',
//                           style: GoogleFonts.cairo(
//                             color: Colors.white,
//                             fontSize: 32,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       '${grades.length} درجات',
//                       style: GoogleFonts.cairo(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),

//             // Grade List
//             ...grades.map((g) => _GradeItem(grade: g, color: color)),
//           ],
//         );
//       },
//     );
//   }
// }

// class _GradeItem extends StatelessWidget {
//   final GradeModel grade;
//   final Color color;

//   const _GradeItem({required this.grade, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Theme.of(context).cardColor,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isDark ? AppColors.borderDark : AppColors.borderLight,
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Center(
//               child: Text(
//                 grade.grade,
//                 style: GoogleFonts.cairo(
//                   color: color,
//                   fontWeight: FontWeight.w900,
//                   fontSize: 16,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   grade.examTitle ?? 'امتحان',
//                   style: GoogleFonts.cairo(
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 if (grade.examDate != null)
//                   Text(
//                     DateFormat('dd/MM/yyyy').format(grade.examDate!),
//                     style: GoogleFonts.cairo(
//                       color: isDark
//                           ? AppColors.textSecondDark
//                           : AppColors.textSecondLight,
//                       fontSize: 12,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Text(
//                 '${grade.marksObtained.toStringAsFixed(0)}',
//                 style: GoogleFonts.cairo(
//                   color: color,
//                   fontWeight: FontWeight.w800,
//                   fontSize: 20,
//                 ),
//               ),
//               Text(
//                 'من ${grade.totalMarks.toStringAsFixed(0)}',
//                 style: GoogleFonts.cairo(
//                   color: isDark
//                       ? AppColors.textSecondDark
//                       : AppColors.textSecondLight,
//                   fontSize: 11,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ══════════════════════════════════════
// //  Exams Tab
// // ══════════════════════════════════════
// class _ExamsTab extends StatelessWidget {
//   final String subjectId;
//   final Color color;

//   const _ExamsTab({required this.subjectId, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ExamsCubit, ExamsState>(
//       builder: (context, state) {
//         if (state is ExamsLoading) {
//           return ListView(
//             padding: const EdgeInsets.all(16),
//             children: const [
//               ShimmerCard(height: 90),
//               ShimmerCard(height: 90),
//             ],
//           );
//         }

//         if (state is ExamsError) {
//           return AppErrorWidget(
//             message: state.message,
//             onRetry: () => context
//                 .read<ExamsCubit>()
//                 .loadExams(subjectId: subjectId, refresh: true),
//           );
//         }

//         if (state is! ExamsLoaded) {
//           return const EmptyState(
//             icon: Icons.edit_note_outlined,
//             title: 'لا توجد امتحانات',
//             subtitle: 'لم يتم تسجيل امتحانات لهذه المادة بعد',
//           );
//         }

//         final exams = state.exams
//             .where((e) => e.subjectId == subjectId)
//             .toList();

//         if (exams.isEmpty) {
//           return const EmptyState(
//             icon: Icons.edit_note_outlined,
//             title: 'لا توجد امتحانات',
//             subtitle: 'لم يتم تسجيل امتحانات لهذه المادة بعد',
//           );
//         }

//         return ListView(
//           padding: const EdgeInsets.all(16),
//           children: exams.map((e) => _ExamItem(exam: e, color: color)).toList(),
//         );
//       },
//     );
//   }
// }

// class _ExamItem extends StatelessWidget {
//   final ExamModel exam;
//   final Color color;

//   const _ExamItem({required this.exam, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final isUpcoming = exam.isUpcoming;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Theme.of(context).cardColor,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isUpcoming
//               ? color.withOpacity(0.3)
//               : (isDark ? AppColors.borderDark : AppColors.borderLight),
//           width: isUpcoming ? 1.5 : 1,
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Center(
//               child: Icon(
//                 isUpcoming ? Icons.event_available_rounded : Icons.event_busy_rounded,
//                 color: color,
//                 size: 24,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   exam.title,
//                   style: GoogleFonts.cairo(
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   DateFormat('EEEE, dd/MM/yyyy', 'ar').format(exam.date),
//                   style: GoogleFonts.cairo(
//                     color: isDark
//                         ? AppColors.textSecondDark
//                         : AppColors.textSecondLight,
//                     fontSize: 12,
//                   ),
//                 ),
//                 if (exam.duration != null)
//                   Text(
//                     'المدة: ${exam.duration} دقيقة',
//                     style: GoogleFonts.cairo(
//                       color: isDark
//                           ? AppColors.textSecondDark
//                           : AppColors.textSecondLight,
//                       fontSize: 11,
//                     ),
//                   ),
//               ],
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//             decoration: BoxDecoration(
//               color: isUpcoming ? color.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Text(
//               isUpcoming ? 'قادم' : 'انتهى',
//               style: GoogleFonts.cairo(
//                 color: isUpcoming ? color : AppColors.error,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 11,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ══════════════════════════════════════
// //  Materials Tab
// // ══════════════════════════════════════
// class _MaterialsTab extends StatelessWidget {
//   final String subjectId;
//   final Color color;

//   const _MaterialsTab({required this.subjectId, required this.color});

//   @override
//   Widget build(BuildContext context) {
//     // Use existing Materials logic
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.folder_open_rounded,
//             size: 64,
//             color: color.withOpacity(0.3),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             'مواد المادة التعليمية',
//             style: GoogleFonts.cairo(
//               fontSize: 18,
//               fontWeight: FontWeight.w700,
//               color: color,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'سيتم عرض المواد الخاصة بهذه المادة هنا',
//             style: GoogleFonts.cairo(
//               color: Theme.of(context).brightness == Brightness.dark
//                   ? AppColors.textSecondDark
//                   : AppColors.textSecondLight,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// ════════════════════════════════════════════════════
//  subject_detail_page.dart - صفحة تفاصيل المادة
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/data/models/subject_model.dart';
import 'package:student_app/data/models/grade_model.dart';
import 'package:student_app/data/models/exam_model.dart';
import 'package:student_app/presentation/cubits/grades/grades_cubit.dart';
import 'package:student_app/presentation/cubits/exams/exams_cubit.dart';
import 'package:student_app/presentation/widgets/app_widgets.dart';

class SubjectDetailPage extends StatefulWidget {
  final SubjectModel subject;

  const SubjectDetailPage({super.key, required this.subject});

  @override
  State<SubjectDetailPage> createState() => _SubjectDetailPageState();
}

class _SubjectDetailPageState extends State<SubjectDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() {
    context.read<GradesCubit>().loadGrades(subjectId: widget.subject.id);
    context.read<ExamsCubit>().loadExams(subjectId: widget.subject.id);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = AppColors.subjectColors[widget.subject.colorIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.subject.name,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          unselectedLabelStyle: GoogleFonts.cairo(fontSize: 13),
          indicatorColor: color,
          labelColor: color,
          unselectedLabelColor: isDark
              ? AppColors.textSecondDark
              : AppColors.textSecondLight,
          tabs: const [
            Tab(icon: Icon(Icons.grade_rounded), text: 'الدرجات'),
            Tab(icon: Icon(Icons.edit_note_rounded), text: 'الامتحانات'),
            Tab(icon: Icon(Icons.folder_rounded), text: 'المواد'),
          ],
        ),
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider<GradesCubit>.value(
            value: context.read<GradesCubit>(),
          ),
          BlocProvider<ExamsCubit>.value(
            value: context.read<ExamsCubit>(),
          ),
        ],
        child: TabBarView(
          controller: _tabController,
          children: [
            _GradesTab(subjectId: widget.subject.id, color: color),
            _ExamsTab(subjectId: widget.subject.id, color: color),
            _MaterialsTab(subjectId: widget.subject.id, color: color),
          ],
        ),
      ),
    );
  }
}

class _GradesTab extends StatelessWidget {
  final String subjectId;
  final Color color;

  const _GradesTab({required this.subjectId, required this.color});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GradesCubit, GradesState>(
      builder: (context, state) {
        if (state is GradesLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              ShimmerCard(height: 80),
              ShimmerCard(height: 80),
              ShimmerCard(height: 80),
            ],
          );
        }

        if (state is GradesError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () => context
                .read<GradesCubit>()
                .loadGrades(subjectId: subjectId, refresh: true),
          );
        }

        if (state is! GradesLoaded) {
          return const EmptyState(
            icon: Icons.grade_outlined,
            title: 'لا توجد درجات',
            subtitle: 'لم يتم تسجيل درجات لهذه المادة بعد',
          );
        }

        final grades = state.grades
            .where((g) => g.subjectId == subjectId)
            .toList();

        if (grades.isEmpty) {
          return const EmptyState(
            icon: Icons.grade_outlined,
            title: 'لا توجد درجات',
            subtitle: 'لم يتم تسجيل درجات لهذه المادة بعد',
          );
        }

        final avg = grades.isEmpty
            ? 0.0
            : grades.map((g) => g.percentage).reduce((a, b) => a + b) /
                grades.length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'متوسط المادة',
                          style: GoogleFonts.cairo(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${avg.toStringAsFixed(1)}%',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${grades.length} درجات',
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...grades.map((g) => _GradeItem(grade: g, color: color)),
          ],
        );
      },
    );
  }
}

class _GradeItem extends StatelessWidget {
  final GradeModel grade;
  final Color color;

  const _GradeItem({required this.grade, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                grade.grade,
                style: GoogleFonts.cairo(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  grade.examTitle ?? 'امتحان',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (grade.examDate != null)
                  Text(
                    DateFormat('dd/MM/yyyy').format(grade.examDate!),
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${grade.marksObtained.toStringAsFixed(0)}',
                style: GoogleFonts.cairo(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              Text(
                'من ${grade.totalMarks.toStringAsFixed(0)}',
                style: GoogleFonts.cairo(
                  color: isDark
                      ? AppColors.textSecondDark
                      : AppColors.textSecondLight,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExamsTab extends StatelessWidget {
  final String subjectId;
  final Color color;

  const _ExamsTab({required this.subjectId, required this.color});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExamsCubit, ExamsState>(
      builder: (context, state) {
        if (state is ExamsLoading) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: const [
              ShimmerCard(height: 90),
              ShimmerCard(height: 90),
            ],
          );
        }

        if (state is ExamsError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () => context
                .read<ExamsCubit>()
                .loadExams(subjectId: subjectId, refresh: true),
          );
        }

        if (state is! ExamsLoaded) {
          return const EmptyState(
            icon: Icons.edit_note_outlined,
            title: 'لا توجد امتحانات',
            subtitle: 'لم يتم تسجيل امتحانات لهذه المادة بعد',
          );
        }

        final exams = state.exams
            .where((e) => e.subjectId == subjectId)
            .toList();

        if (exams.isEmpty) {
          return const EmptyState(
            icon: Icons.edit_note_outlined,
            title: 'لا توجد امتحانات',
            subtitle: 'لم يتم تسجيل امتحانات لهذه المادة بعد',
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: exams.map((e) => _ExamItem(exam: e, color: color)).toList(),
        );
      },
    );
  }
}

class _ExamItem extends StatelessWidget {
  final ExamModel exam;
  final Color color;

  const _ExamItem({required this.exam, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isUpcoming = exam.isUpcoming;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUpcoming
              ? color.withOpacity(0.3)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isUpcoming ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                isUpcoming
                    ? Icons.event_available_rounded
                    : Icons.event_busy_rounded,
                color: color,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.title,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, dd/MM/yyyy', 'ar').format(exam.date),
                  style: GoogleFonts.cairo(
                    color: isDark
                        ? AppColors.textSecondDark
                        : AppColors.textSecondLight,
                    fontSize: 12,
                  ),
                ),
                if (exam.duration != null)
                  Text(
                    'المدة: ${exam.duration} دقيقة',
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isUpcoming
                  ? color.withOpacity(0.1)
                  : AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              isUpcoming ? 'قادم' : 'انتهى',
              style: GoogleFonts.cairo(
                color: isUpcoming ? color : AppColors.error,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaterialsTab extends StatelessWidget {
  final String subjectId;
  final Color color;

  const _MaterialsTab({required this.subjectId, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open_rounded,
            size: 64,
            color: color.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'مواد المادة التعليمية',
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'سيتم عرض المواد الخاصة بهذه المادة هنا',
            style: GoogleFonts.cairo(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.textSecondDark
                  : AppColors.textSecondLight,
            ),
          ),
        ],
      ),
    );
  }
}