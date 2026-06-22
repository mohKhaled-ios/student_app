// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:student_app/presentation/pages/exams/ExamTakePage.dart';
// import '../../../core/theme/app_colors.dart';
// import '../../cubits/exams/exams_cubit.dart';
// import '../../../data/models/exam_model.dart';
// import '../../widgets/app_widgets.dart';

// class ExamsPage extends StatefulWidget {
//   const ExamsPage({super.key});

//   @override
//   State<ExamsPage> createState() => _ExamsPageState();
// }

// class _ExamsPageState extends State<ExamsPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//     WidgetsBinding.instance.addPostFrameCallback((_) => _load());
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   void _load({bool refresh = false}) {
//     // ✅ IMPORTANT: مش بنمرر classId خالص
//     context.read<ExamsCubit>().loadExams(refresh: refresh);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'الامتحانات',
//           style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
//         ),
//         bottom: TabBar(
//           controller: _tabController,
//           labelStyle: GoogleFonts.cairo(
//             fontWeight: FontWeight.w700,
//             fontSize: 14,
//           ),
//           unselectedLabelStyle: GoogleFonts.cairo(fontSize: 14),
//           indicatorColor: AppColors.primary,
//           labelColor: AppColors.primary,
//           unselectedLabelColor: isDark
//               ? AppColors.textSecondDark
//               : AppColors.textSecondLight,
//           tabs: const [
//             Tab(text: '⏳ القادمة'),
//             Tab(text: '📚 السابقة'),
//           ],
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh_rounded),
//             onPressed: () => _load(refresh: true),
//           ),
//         ],
//       ),
//       body: BlocBuilder<ExamsCubit, ExamsState>(
//         builder: (context, state) {
//           if (state is ExamsLoaded) {
//             print('📊 Total exams: ${state.exams.length}');
//             print('📈 Upcoming: ${state.upcoming.length}');
//             print('📉 Past: ${state.past.length}');

//             // ✅ طباعة تفاصيل كل امتحان
//             for (var exam in state.exams) {
//               print('📅 Exam: ${exam.title}');
//               print('   - Date: ${exam.date}');
//               print('   - ClassId: ${exam.classId ?? 'NULL'}');
//               print('   - IsUpcoming: ${exam.isUpcoming}');
//               print('---');
//             }
//           }

//           if (state is ExamsLoading) {
//             return ListView(
//               padding: const EdgeInsets.all(20),
//               children: const [
//                 ShimmerCard(height: 110),
//                 ShimmerCard(height: 110),
//                 ShimmerCard(height: 110),
//                 ShimmerCard(height: 110),
//               ],
//             );
//           }

//           if (state is ExamsError) {
//             return AppErrorWidget(
//               message: state.message,
//               onRetry: () => _load(refresh: true),
//             );
//           }

//           if (state is! ExamsLoaded) {
//             return const EmptyState(
//               icon: Icons.edit_note_outlined,
//               title: 'لا توجد امتحانات',
//             );
//           }

//           if (state.exams.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(
//                     Icons.edit_note_outlined,
//                     size: 64,
//                     color: AppColors.textSecondLight,
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'لا توجد امتحانات',
//                     style: GoogleFonts.cairo(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'قم بإضافة امتحانات جديدة',
//                     style: GoogleFonts.cairo(color: AppColors.textSecondLight),
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton.icon(
//                     onPressed: () => _load(refresh: true),
//                     icon: const Icon(Icons.refresh_rounded),
//                     label: Text('إعادة تحميل', style: GoogleFonts.cairo()),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return TabBarView(
//             controller: _tabController,
//             children: [
//               _ExamsList(
//                 exams: state.upcoming,
//                 emptyTitle: 'لا توجد امتحانات قادمة',
//                 emptySubtitle: 'استمتع بوقتك 😄',
//                 emptyIcon: Icons.event_available_rounded,
//                 isUpcoming: true,
//                 onRefresh: () => _load(refresh: true),
//               ),
//               _ExamsList(
//                 exams: state.past,
//                 emptyTitle: 'لا توجد امتحانات سابقة',
//                 emptySubtitle: 'لم تُسجَّل امتحانات بعد',
//                 emptyIcon: Icons.history_edu_rounded,
//                 isUpcoming: false,
//                 onRefresh: () => _load(refresh: true),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }

// class _ExamsList extends StatelessWidget {
//   final List<ExamModel> exams;
//   final String emptyTitle;
//   final String emptySubtitle;
//   final IconData emptyIcon;
//   final bool isUpcoming;
//   final VoidCallback onRefresh;

//   const _ExamsList({
//     required this.exams,
//     required this.emptyTitle,
//     required this.emptySubtitle,
//     required this.emptyIcon,
//     required this.isUpcoming,
//     required this.onRefresh,
//   });

//   @override
//   Widget build(BuildContext context) {
//     if (exams.isEmpty) {
//       return EmptyState(
//         icon: emptyIcon,
//         title: emptyTitle,
//         subtitle: emptySubtitle,
//       );
//     }

//     return RefreshIndicator(
//       color: AppColors.primary,
//       onRefresh: () async => onRefresh(),
//       child: ListView.builder(
//         padding: const EdgeInsets.all(20),
//         itemCount: exams.length,
//         itemBuilder: (_, i) {
//           final exam = exams[i];
//           return GestureDetector(
//             onTap: () {
//               if (isUpcoming) {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ExamTakePage(exam: exam)),
//                 );
//               } else {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text(
//                       'هذا الامتحان قد انتهى',
//                       style: GoogleFonts.cairo(),
//                     ),
//                     backgroundColor: AppColors.warning,
//                   ),
//                 );
//               }
//             },
//             child: _ExamCard(exam: exam, isUpcoming: isUpcoming),
//           );
//         },
//       ),
//     );
//   }
// }

// class _ExamCard extends StatelessWidget {
//   final ExamModel exam;
//   final bool isUpcoming;

//   const _ExamCard({required this.exam, required this.isUpcoming});

//   Color _cardColor() {
//     if (!isUpcoming) return AppColors.textSecondLight;
//     final d = exam.daysLeft;
//     if (d == 0) return AppColors.error;
//     if (d <= 3) return AppColors.error;
//     if (d <= 7) return AppColors.warning;
//     return AppColors.primary;
//   }

//   String _badgeText() {
//     if (!isUpcoming) return 'انتهى';
//     final d = exam.daysLeft;
//     if (d == 0) return 'اليوم!';
//     if (d == 1) return 'غداً!';
//     if (d <= 7) return 'بعد $d أيام';
//     return 'بعد $d يوم';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final color = _cardColor();
//     final badge = _badgeText();
//     final isDark = Theme.of(context).brightness == Brightness.dark;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       decoration: BoxDecoration(
//         color: Theme.of(context).cardColor,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isUpcoming
//               ? color.withOpacity(0.35)
//               : (isDark ? AppColors.borderDark : AppColors.borderLight),
//           width: isUpcoming ? 1.5 : 1,
//         ),
//         boxShadow: isUpcoming
//             ? [
//                 BoxShadow(
//                   color: color.withOpacity(0.1),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ]
//             : null,
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               width: 58,
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     DateFormat('d').format(exam.date),
//                     style: GoogleFonts.cairo(
//                       color: color,
//                       fontSize: 22,
//                       fontWeight: FontWeight.w800,
//                     ),
//                   ),
//                   Text(
//                     DateFormat('MMM', 'ar').format(exam.date),
//                     style: GoogleFonts.cairo(
//                       color: color,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   Text(
//                     DateFormat('yyyy').format(exam.date),
//                     style: GoogleFonts.cairo(
//                       color: color.withOpacity(0.7),
//                       fontSize: 11,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           exam.title,
//                           style: GoogleFonts.cairo(
//                             fontWeight: FontWeight.w700,
//                             fontSize: 16,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: color.withOpacity(0.12),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: Text(
//                           badge,
//                           style: GoogleFonts.cairo(
//                             color: color,
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 6),
//                   if (exam.subjectName != null)
//                     _InfoRow(
//                       icon: Icons.book_outlined,
//                       text: exam.subjectName!,
//                       isDark: isDark,
//                     ),
//                   const SizedBox(height: 4),
//                   _InfoRow(
//                     icon: Icons.calendar_today_outlined,
//                     text: DateFormat('EEEE', 'ar').format(exam.date),
//                     isDark: isDark,
//                   ),
//                   const SizedBox(height: 4),
//                   Wrap(
//                     spacing: 16,
//                     runSpacing: 4,
//                     children: [
//                       if (exam.duration != null)
//                         _InfoRow(
//                           icon: Icons.access_time_rounded,
//                           text: '${exam.duration} دقيقة',
//                           isDark: isDark,
//                         ),
//                       if (exam.totalMarks != null && exam.totalMarks! > 0)
//                         _InfoRow(
//                           icon: Icons.grade_outlined,
//                           text: '${exam.totalMarks!.toStringAsFixed(0)} درجة',
//                           isDark: isDark,
//                         ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _InfoRow extends StatelessWidget {
//   final IconData icon;
//   final String text;
//   final bool isDark;

//   const _InfoRow({
//     required this.icon,
//     required this.text,
//     required this.isDark,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(
//           icon,
//           size: 14,
//           color: isDark ? AppColors.textSecondDark : AppColors.textSecondLight,
//         ),
//         const SizedBox(width: 4),
//         Text(
//           text,
//           style: GoogleFonts.cairo(
//             color: isDark
//                 ? AppColors.textSecondDark
//                 : AppColors.textSecondLight,
//             fontSize: 13,
//           ),
//         ),
//       ],
//     );
//   }
// }
// ════════════════════════════════════════════════════
//  exams_page.dart - نسخة سليمة
// ════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:student_app/presentation/pages/exams/ExamTakePage.dart';
import '../../../core/theme/app_colors.dart';
import '../../cubits/exams/exams_cubit.dart';
import '../../../data/models/exam_model.dart';
import '../../widgets/app_widgets.dart';

class ExamsPage extends StatefulWidget {
  const ExamsPage({super.key});

  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _load({bool refresh = false}) {
    print('🔄 ===== START LOADING EXAMS =====');
    context.read<ExamsCubit>().loadExams(refresh: refresh);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الامتحانات',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.cairo(
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
          unselectedLabelStyle: GoogleFonts.cairo(fontSize: 14),
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: isDark
              ? AppColors.textSecondDark
              : AppColors.textSecondLight,
          tabs: const [
            Tab(text: '⏳ القادمة'),
            Tab(text: '📚 السابقة'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(refresh: true),
          ),
        ],
      ),
      body: BlocBuilder<ExamsCubit, ExamsState>(
        builder: (context, state) {
          print('📊 Current State: ${state.runtimeType}');

          if (state is ExamsLoaded) {
            print('📊 ===== EXAM DATA =====');
            print('📊 Total exams: ${state.exams.length}');

            for (int i = 0; i < state.exams.length; i++) {
              final exam = state.exams[i];
              final now = DateTime.now();
              final today = DateTime(now.year, now.month, now.day);
              final examDate = DateTime(
                exam.date.year,
                exam.date.month,
                exam.date.day,
              );
              final isUpcoming =
                  examDate.isAtSameMomentAs(today) || examDate.isAfter(today);

              print('📅 Exam #${i + 1}:');
              print('   - Title: ${exam.title}');
              print('   - Date: ${exam.date}');
              print('   - Year: ${exam.date.year}');
              print('   - Month: ${exam.date.month}');
              print('   - Day: ${exam.date.day}');
              print('   - ExamDate (only): $examDate');
              print('   - Today: $today');
              print('   - Is Upcoming: $isUpcoming');
              print('   - ClassId: ${exam.classId ?? "NULL"}');
              print('   - Subject: ${exam.subjectName ?? "N/A"}');
              print('---');
            }

            print('📈 Upcoming count: ${state.upcoming.length}');
            print('📉 Past count: ${state.past.length}');
            print('====================================');
          }

          if (state is ExamsLoading) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                ShimmerCard(height: 110),
                ShimmerCard(height: 110),
                ShimmerCard(height: 110),
                ShimmerCard(height: 110),
              ],
            );
          }

          if (state is ExamsError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => _load(refresh: true),
            );
          }

          if (state is! ExamsLoaded) {
            return const EmptyState(
              icon: Icons.edit_note_outlined,
              title: 'لا توجد امتحانات',
            );
          }

          if (state.exams.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.edit_note_outlined,
                    size: 64,
                    color: AppColors.textSecondLight,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد امتحانات',
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'قم بإضافة امتحانات جديدة',
                    style: GoogleFonts.cairo(color: AppColors.textSecondLight),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _load(refresh: true),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text('إعادة تحميل', style: GoogleFonts.cairo()),
                  ),
                ],
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _ExamsList(
                exams: state.upcoming,
                emptyTitle: 'لا توجد امتحانات قادمة',
                emptySubtitle: 'استمتع بوقتك 😄',
                emptyIcon: Icons.event_available_rounded,
                isUpcoming: true,
                onRefresh: () => _load(refresh: true),
              ),
              _ExamsList(
                exams: state.past,
                emptyTitle: 'لا توجد امتحانات سابقة',
                emptySubtitle: 'لم تُسجَّل امتحانات بعد',
                emptyIcon: Icons.history_edu_rounded,
                isUpcoming: false,
                onRefresh: () => _load(refresh: true),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExamsList extends StatelessWidget {
  final List<ExamModel> exams;
  final String emptyTitle;
  final String emptySubtitle;
  final IconData emptyIcon;
  final bool isUpcoming;
  final VoidCallback onRefresh;

  const _ExamsList({
    required this.exams,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.emptyIcon,
    required this.isUpcoming,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (exams.isEmpty) {
      return EmptyState(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => onRefresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: exams.length,
        itemBuilder: (_, i) {
          final exam = exams[i];
          return GestureDetector(
            onTap: () {
              if (isUpcoming) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExamTakePage(exam: exam)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'هذا الامتحان قد انتهى',
                      style: GoogleFonts.cairo(),
                    ),
                    backgroundColor: AppColors.warning,
                  ),
                );
              }
            },
            child: _ExamCard(exam: exam, isUpcoming: isUpcoming),
          );
        },
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamModel exam;
  final bool isUpcoming;

  const _ExamCard({required this.exam, required this.isUpcoming});

  Color _cardColor() {
    if (!isUpcoming) return AppColors.textSecondLight;
    final d = exam.daysLeft;
    if (d == 0) return AppColors.error;
    if (d <= 3) return AppColors.error;
    if (d <= 7) return AppColors.warning;
    return AppColors.primary;
  }

  String _badgeText() {
    if (!isUpcoming) return 'انتهى';
    final d = exam.daysLeft;
    if (d == 0) return 'اليوم!';
    if (d == 1) return 'غداً!';
    if (d <= 7) return 'بعد $d أيام';
    return 'بعد $d يوم';
  }

  @override
  Widget build(BuildContext context) {
    final color = _cardColor();
    final badge = _badgeText();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUpcoming
              ? color.withOpacity(0.35)
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isUpcoming ? 1.5 : 1,
        ),
        boxShadow: isUpcoming
            ? [
                BoxShadow(
                  color: color.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('d').format(exam.date),
                    style: GoogleFonts.cairo(
                      color: color,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    DateFormat('MMM', 'ar').format(exam.date),
                    style: GoogleFonts.cairo(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    DateFormat('yyyy').format(exam.date),
                    style: GoogleFonts.cairo(
                      color: color.withOpacity(0.7),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          exam.title,
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badge,
                          style: GoogleFonts.cairo(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (exam.subjectName != null)
                    _InfoRow(
                      icon: Icons.book_outlined,
                      text: exam.subjectName!,
                      isDark: isDark,
                    ),
                  const SizedBox(height: 4),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    text: DateFormat('EEEE', 'ar').format(exam.date),
                    isDark: isDark,
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      if (exam.duration != null)
                        _InfoRow(
                          icon: Icons.access_time_rounded,
                          text: '${exam.duration} دقيقة',
                          isDark: isDark,
                        ),
                      if (exam.totalMarks != null && exam.totalMarks! > 0)
                        _InfoRow(
                          icon: Icons.grade_outlined,
                          text: '${exam.totalMarks!.toStringAsFixed(0)} درجة',
                          isDark: isDark,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const _InfoRow({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: isDark ? AppColors.textSecondDark : AppColors.textSecondLight,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.cairo(
            color: isDark
                ? AppColors.textSecondDark
                : AppColors.textSecondLight,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
