import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/theme/app_colors.dart';
import '../../cubits/attendance/attendance_cubit.dart';
import '../../cubits/auth/auth_cubit.dart';
import '../../../data/models/attendance_model.dart';
import '../../widgets/app_widgets.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load({bool refresh = false}) {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<AttendanceCubit>().loadAttendance(
        studentId: auth.user.id,
        refresh: refresh,
      );
      context.read<AttendanceCubit>().loadStats(auth.user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الحضور والغياب',
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _load(refresh: true),
          ),
        ],
      ),
      body: BlocBuilder<AttendanceCubit, AttendanceState>(
        builder: (context, state) {
          // ── Loading ──
          if (state is AttendanceLoading) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: const [
                ShimmerCard(height: 200),
                ShimmerCard(height: 180),
                ShimmerCard(height: 70),
                ShimmerCard(height: 70),
                ShimmerCard(height: 70),
              ],
            );
          }

          // ── Error ──
          if (state is AttendanceError) {
            return AppErrorWidget(
              message: state.message,
              onRetry: () => _load(refresh: true),
            );
          }

          // ── Empty ──
          if (state is! AttendanceLoaded || state.records.isEmpty) {
            return const EmptyState(
              icon: Icons.fact_check_outlined,
              title: 'لا توجد سجلات حضور',
              subtitle: 'ستظهر سجلات حضورك هنا',
            );
          }

          // ── Loaded ──
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => _load(refresh: true),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Summary
                _AttendanceSummaryCard(state: state),
                const SizedBox(height: 20),

                // Pie Chart
                _AttendancePieChart(state: state),
                const SizedBox(height: 20),

                // Warning
                if (state.isAtRisk) ...[
                  _AttendanceWarning(rate: state.absenceRate),
                  const SizedBox(height: 16),
                ],

                // Records
                Text(
                  'سجل الحضور (${state.records.length})',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),

                ...state.records
                    .take(50)
                    .map((r) => _AttendanceRecord(record: r)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ══════════════════════════════════════
//  Summary Card
// ══════════════════════════════════════
class _AttendanceSummaryCard extends StatelessWidget {
  final AttendanceLoaded state;
  const _AttendanceSummaryCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final color = state.isAtRisk ? AppColors.error : AppColors.success;
    final rate = state.attendanceRate / 100;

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
      child: Column(
        children: [
          Row(
            children: [
              // دائرة النسبة
              CircularPercentIndicator(
                radius: 58,
                lineWidth: 10,
                percent: rate.clamp(0.0, 1.0),
                center: Text(
                  '${state.attendanceRate.toStringAsFixed(1)}%',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                progressColor: Colors.white,
                backgroundColor: Colors.white.withOpacity(0.3),
                circularStrokeCap: CircularStrokeCap.round,
              ),
              const SizedBox(width: 24),
              // الأرقام
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Row('📗', 'حاضر', state.presentDays),
                    const SizedBox(height: 8),
                    _Row('📕', 'غائب', state.absentDays),
                    const SizedBox(height: 8),
                    _Row('📙', 'متأخر', state.lateDays),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'إجمالي ${state.totalDays} يوم دراسي',
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _Row(String emoji, String label, int count) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 8),
        Text(
          '$label: $count',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════
//  Pie Chart
// ══════════════════════════════════════
class _AttendancePieChart extends StatelessWidget {
  final AttendanceLoaded state;
  const _AttendancePieChart({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.totalDays == 0) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 190,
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
          Expanded(
            flex: 3,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 34,
                sections: [
                  if (state.presentDays > 0)
                    PieChartSectionData(
                      value: state.presentDays.toDouble(),
                      color: AppColors.success,
                      radius: 38,
                      showTitle: false,
                    ),
                  if (state.absentDays > 0)
                    PieChartSectionData(
                      value: state.absentDays.toDouble(),
                      color: AppColors.error,
                      radius: 38,
                      showTitle: false,
                    ),
                  if (state.lateDays > 0)
                    PieChartSectionData(
                      value: state.lateDays.toDouble(),
                      color: AppColors.warning,
                      radius: 38,
                      showTitle: false,
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(
                  color: AppColors.success,
                  label: 'حاضر',
                  count: state.presentDays,
                ),
                const SizedBox(height: 10),
                _LegendItem(
                  color: AppColors.error,
                  label: 'غائب',
                  count: state.absentDays,
                ),
                const SizedBox(height: 10),
                _LegendItem(
                  color: AppColors.warning,
                  label: 'متأخر',
                  count: state.lateDays,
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
//  Warning Banner
// ══════════════════════════════════════
class _AttendanceWarning extends StatelessWidget {
  final double rate;
  const _AttendanceWarning({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.error,
            size: 26,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '⚠️ نسبة غيابك ${rate.toStringAsFixed(1)}% — خطر الحرمان إذا تجاوزت 25%',
              style: GoogleFonts.cairo(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════
//  Legend Item
// ══════════════════════════════════════
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$label ($count)',
          style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════
//  Attendance Record Row
// ══════════════════════════════════════
class _AttendanceRecord extends StatelessWidget {
  final AttendanceModel record;
  const _AttendanceRecord({required this.record});

  @override
  Widget build(BuildContext context) {
    final color = record.isPresent
        ? AppColors.success
        : record.isLate
        ? AppColors.warning
        : AppColors.error;

    final icon = record.isPresent
        ? Icons.check_circle_rounded
        : record.isLate
        ? Icons.access_time_rounded
        : Icons.cancel_rounded;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE، d MMMM yyyy', 'ar').format(record.date),
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (record.className != null && record.className!.isNotEmpty)
                  Text(
                    record.className!,
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                      fontSize: 12,
                    ),
                  ),
                if (record.notes != null && record.notes!.isNotEmpty)
                  Text(
                    record.notes!,
                    style: GoogleFonts.cairo(
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Text(
              record.arabicStatus,
              style: GoogleFonts.cairo(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
