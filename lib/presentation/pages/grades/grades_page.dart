import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../cubits/grades/grades_cubit.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../../data/models/grade_model.dart';
import '../../widgets/app_widgets.dart';

class GradesPage extends StatefulWidget {
  const GradesPage({super.key});

  @override
  State<GradesPage> createState() => _GradesPageState();
}

class _GradesPageState extends State<GradesPage> {
  String? _selectedSubject;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load({bool refresh = false}) {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<GradesCubit>().loadGrades(
        studentId: auth.user.id,
        refresh: refresh,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الدرجات',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(refresh: true),
          ),
        ],
      ),
      body: BlocBuilder<GradesCubit, GradesState>(
        builder: (context, state) {
          // ── Loading ──
          if (state is GradesLoading) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                ShimmerCard(height: 160),
                ShimmerCard(height: 180),
                ShimmerCard(height: 70),
                ShimmerCard(height: 70),
                ShimmerCard(height: 70),
              ],
            );
          }

          // ── Error ──
          if (state is GradesError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => _load(refresh: true),
            );
          }

          // ── Empty ──
          if (state is! GradesLoaded || state.grades.isEmpty) {
            return const EmptyState(
              icon: Icons.grade_outlined,
              title: 'لا توجد درجات بعد',
              subtitle: 'ستظهر درجاتك هنا بعد إدخالها من المدرسة',
            );
          }

          // ── Loaded ──
          final subjects = state.grades
              .map((g) => g.subjectName ?? '')
              .where((s) => s.isNotEmpty)
              .toSet()
              .toList();

          final filtered = _selectedSubject == null
              ? state.grades
              : state.grades
                    .where((g) => g.subjectName == _selectedSubject)
                    .toList();

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => _load(refresh: true),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Average Card
                _AverageCard(
                  average: state.average,
                  gradesCount: state.grades.length,
                ),
                const SizedBox(height: 20),

                // Bar Chart
                if (state.grades.length > 1) ...[
                  _GradesBarChart(grades: state.grades),
                  const SizedBox(height: 20),
                ],

                // Subject Filter
                Text(
                  'تفاصيل الدرجات',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _SubjectChip(
                        label: 'الكل',
                        selected: _selectedSubject == null,
                        onTap: () => setState(() => _selectedSubject = null),
                      ),
                      ...subjects.map(
                        (s) => _SubjectChip(
                          label: s,
                          selected: _selectedSubject == s,
                          onTap: () => setState(() => _selectedSubject = s),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Grades List
                ...filtered.map((g) => _GradeCard(grade: g)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════
//  Average Card
// ══════════════════════════════════════
class _AverageCard extends StatelessWidget {
  final double average;
  final int gradesCount;

  const _AverageCard({required this.average, required this.gradesCount});

  String get _letter {
    if (average >= 90) return 'A+';
    if (average >= 80) return 'A';
    if (average >= 70) return 'B';
    if (average >= 60) return 'C';
    if (average >= 50) return 'D';
    return 'F';
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.gradeColor(_letter);
    final label = AppColors.gradeLabel(_letter);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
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
                  'المتوسط العام',
                  style: GoogleFonts.cairo(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${average.toStringAsFixed(1)}%',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                _letter,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '$gradesCount درجة',
                style: GoogleFonts.cairo(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
//  Bar Chart
// ══════════════════════════════════════
class _GradesBarChart extends StatelessWidget {
  final List<GradeModel> grades;
  const _GradesBarChart({required this.grades});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final recent = grades.take(6).toList().reversed.toList();

    return Container(
      height: 210,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'آخر الدرجات',
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, _) {
                        final i = value.toInt();
                        if (i < 0 || i >= recent.length) {
                          return const SizedBox.shrink();
                        }
                        return Text(
                          recent[i].grade,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: recent.asMap().entries.map((e) {
                  final color = AppColors.gradeColor(e.value.grade);
                  return BarChartGroupData(
                    x: e.key,
                    barRods: [
                      BarChartRodData(
                        toY: e.value.percentage,
                        color: color,
                        width: 22,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 100,
                          color: color.withOpacity(0.08),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
//  Subject Filter Chip
// ══════════════════════════════════════
class _SubjectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SubjectChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 8, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: selected ? Colors.white : AppColors.primary,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════
//  Grade Card
// ══════════════════════════════════════
class _GradeCard extends StatelessWidget {
  final GradeModel grade;
  const _GradeCard({required this.grade});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.gradeColor(grade.grade);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          // Grade Badge Circle
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.3), width: 1.5),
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
          const SizedBox(width: 14),

          // Subject & Exam Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  grade.subjectName ?? 'مادة',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  grade.examTitle ?? 'امتحان',
                  style: GoogleFonts.cairo(
                    color: isDark
                        ? AppColors.textSecondDark
                        : AppColors.textSecondLight,
                    fontSize: 12,
                  ),
                ),
                if (grade.examDate != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('d/M/yyyy').format(grade.examDate!),
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                      fontSize: 12,
                    ),
                  ),
                ],
                if (grade.comments != null && grade.comments!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    grade.comments!,
                    style: GoogleFonts.cairo(
                      color: color.withOpacity(0.8),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Score
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                grade.marksObtained.toStringAsFixed(0),
                style: GoogleFonts.cairo(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              Text(
                'من ${grade.totalMarks.toStringAsFixed(0)}',
                style: GoogleFonts.cairo(
                  color: isDark
                      ? AppColors.textSecondDark
                      : AppColors.textSecondLight,
                  fontSize: 12,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${grade.percentage.toStringAsFixed(1)}%',
                  style: GoogleFonts.cairo(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
