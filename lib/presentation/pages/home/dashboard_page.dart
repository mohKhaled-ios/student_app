import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../cubits/grades/grades_cubit.dart';
import '../../cubits/attendance/attendance_cubit.dart';
import '../../cubits/exams/exams_cubit.dart';
import '../../cubits/theme/theme_cubit.dart';
import '../../../data/models/grade_model.dart';
import '../../../data/models/exam_model.dart';
import '../../widgets/app_widgets.dart';
import '../auth/login_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<GradesCubit>().loadGrades(studentId: auth.user.id);
      context.read<AttendanceCubit>()
        ..loadAttendance(studentId: auth.user.id)
        ..loadStats(auth.user.id);
      if (auth.user.classId != null) {
        context.read<ExamsCubit>().loadExams(classId: auth.user.classId);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => _loadData(),
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 20),
                  _buildWelcomeCard(),
                  const SizedBox(height: 24),
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  _buildNextExamSection(),
                  const SizedBox(height: 24),
                  _buildRecentGradesSection(),
                  const SizedBox(height: 24),
                  _buildAttendanceWarningSection(),
                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════
  //  SliverAppBar
  // ══════════════════════════════════════
  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      title: Text(
        'لوحة التحكم',
        style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
      ),
      actions: [
        // زر تبديل الثيم
        BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (ctx, mode) => IconButton(
            icon: Icon(
              mode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: () => ctx.read<ThemeCubit>().toggleTheme(),
          ),
        ),
        // زر تسجيل الخروج
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: Text(
                  'تسجيل الخروج',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
                ),
                content: Text(
                  'هل تريد تسجيل الخروج؟',
                  style: GoogleFonts.cairo(),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text('إلغاء', style: GoogleFonts.cairo()),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    child: Text('خروج', style: GoogleFonts.cairo()),
                  ),
                ],
              ),
            );
            if (confirmed == true && context.mounted) {
              await context.read<AuthCubit>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (_) => false,
                );
              }
            }
          },
        ),
      ],
    );
  }

  // ══════════════════════════════════════
  //  Welcome Card
  // ══════════════════════════════════════
  Widget _buildWelcomeCard() {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (_, state) {
        final name = state is AuthAuthenticated ? state.user.name : 'الطالب';
        final hour = DateTime.now().hour;
        final greeting = hour < 12
            ? 'صباح الخير ☀️'
            : hour < 17
            ? 'مساء الخير 🌤️'
            : 'مساء النور 🌙';

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: GoogleFonts.cairo(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'EEEE، d MMMM yyyy',
                        'ar',
                      ).format(DateTime.now()),
                      style: GoogleFonts.cairo(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.school_rounded, color: Colors.white, size: 56),
            ],
          ),
        );
      },
    );
  }

  // ══════════════════════════════════════
  //  Stats Row (3 بطاقات)
  // ══════════════════════════════════════
  Widget _buildStatsRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إحصائياتك',
          style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // درجات
            Expanded(
              child: BlocBuilder<GradesCubit, GradesState>(
                builder: (_, s) => StatCard(
                  title: 'المتوسط',
                  value: s is GradesLoaded
                      ? '${s.average.toStringAsFixed(1)}%'
                      : '--',
                  icon: Icons.grade_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            // حضور
            Expanded(
              child: BlocBuilder<AttendanceCubit, AttendanceState>(
                builder: (_, s) => StatCard(
                  title: 'الحضور',
                  value: s is AttendanceLoaded
                      ? '${s.attendanceRate.toStringAsFixed(0)}%'
                      : '--',
                  icon: Icons.fact_check_rounded,
                  color: AppColors.success,
                ),
              ),
            ),
            const SizedBox(width: 10),
            // امتحانات قادمة
            Expanded(
              child: BlocBuilder<ExamsCubit, ExamsState>(
                builder: (_, s) => StatCard(
                  title: 'امتحانات',
                  value: s is ExamsLoaded ? '${s.upcoming.length}' : '--',
                  icon: Icons.edit_note_rounded,
                  color: AppColors.warning,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ══════════════════════════════════════
  //  Next Exam Section
  // ══════════════════════════════════════
  Widget _buildNextExamSection() {
    return BlocBuilder<ExamsCubit, ExamsState>(
      builder: (_, state) {
        if (state is! ExamsLoaded) return const SizedBox.shrink();
        final next = state.nextExam;
        if (next == null) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⏰ أقرب امتحان',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _ExamCountdownCard(exam: next),
          ],
        );
      },
    );
  }

  // ══════════════════════════════════════
  //  Recent Grades Section
  // ══════════════════════════════════════
  Widget _buildRecentGradesSection() {
    return BlocBuilder<GradesCubit, GradesState>(
      builder: (_, state) {
        if (state is GradesLoading) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'آخر الدرجات',
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const ShimmerCard(height: 72),
              const ShimmerCard(height: 72),
              const ShimmerCard(height: 72),
            ],
          );
        }
        if (state is! GradesLoaded || state.grades.isEmpty) {
          return const SizedBox.shrink();
        }
        final recent = state.grades.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'آخر الدرجات',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ...recent.map((g) => _DashboardGradeItem(grade: g)),
          ],
        );
      },
    );
  }

  // ══════════════════════════════════════
  //  Attendance Warning Section
  // ══════════════════════════════════════
  Widget _buildAttendanceWarningSection() {
    return BlocBuilder<AttendanceCubit, AttendanceState>(
      builder: (_, state) {
        if (state is! AttendanceLoaded || !state.isAtRisk) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.error.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.error,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '⚠️ تحذير الغياب',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'نسبة غيابك ${state.absenceRate.toStringAsFixed(1)}% — تجاوزت 20%',
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: AppColors.error.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ══════════════════════════════════════
//  Exam Countdown Card Widget
// ══════════════════════════════════════
class _ExamCountdownCard extends StatelessWidget {
  final ExamModel exam;
  const _ExamCountdownCard({required this.exam});

  @override
  Widget build(BuildContext context) {
    final days = exam.daysLeft;
    final color = days == 0
        ? AppColors.error
        : days <= 3
        ? AppColors.error
        : days <= 7
        ? AppColors.warning
        : AppColors.primary;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          // Days Box
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$days',
                  style: GoogleFonts.cairo(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  days == 0 ? 'اليوم' : 'يوم',
                  style: GoogleFonts.cairo(fontSize: 11, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.title,
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                if (exam.subjectName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    exam.subjectName!,
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                      fontSize: 13,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                Text(
                  DateFormat('EEEE d/M/yyyy', 'ar').format(exam.date),
                  style: GoogleFonts.cairo(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
//  Dashboard Grade Item Widget
// ══════════════════════════════════════
class _DashboardGradeItem extends StatelessWidget {
  final GradeModel grade;
  const _DashboardGradeItem({required this.grade});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.gradeColor(grade.grade);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          // Grade Circle
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                grade.grade,
                style: GoogleFonts.cairo(
                  color: color,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Subject & Exam
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  grade.subjectName ?? 'مادة',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  grade.examTitle ?? 'امتحان',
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
          // Score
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
