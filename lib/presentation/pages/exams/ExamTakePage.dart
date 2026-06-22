
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_app/core/theme/app_colors.dart';
import 'package:student_app/data/models/exam_model.dart';

class ExamTakePage extends StatefulWidget {
  final ExamModel exam;

  const ExamTakePage({super.key, required this.exam});

  @override
  State<ExamTakePage> createState() => _ExamTakePageState();
}

class _ExamTakePageState extends State<ExamTakePage> {
  final Map<int, String> _answers = {};
  int _currentQuestionIndex = 0;
  bool _isSubmitted = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.exam.title,
          style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (!_isSubmitted)
            TextButton(
              onPressed: _submitExam,
              child: Text(
                'تسليم',
                style: GoogleFonts.cairo(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: _isSubmitted ? _buildResultScreen() : _buildQuestionScreen(isDark),
    );
  }

  Widget _buildQuestionScreen(bool isDark) {
    final questions = widget.exam.questions ?? [];
    if (questions.isEmpty) {
      return const Center(
        child: Text('لا توجد أسئلة في هذا الامتحان'),
      );
    }

    final question = questions[_currentQuestionIndex];
    final options = question['options'] as List? ?? [];

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_currentQuestionIndex + 1) / questions.length,
          backgroundColor: isDark ? AppColors.borderDark : AppColors.borderLight,
          color: AppColors.primary,
          minHeight: 4,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_currentQuestionIndex + 1}/${questions.length}',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_answers.length}/${questions.length}',
                  style: GoogleFonts.cairo(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? AppColors.borderDark
                          : AppColors.borderLight,
                    ),
                  ),
                  child: Text(
                    question['question'] ?? 'سؤال',
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (options.isNotEmpty) ...[
                  Text(
                    'اختر الإجابة الصحيحة:',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isDark
                          ? AppColors.textSecondDark
                          : AppColors.textSecondLight,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...options.asMap().entries.map(
                    (entry) => _OptionTile(
                      index: entry.key,
                      label: String.fromCharCode(65 + entry.key),
                      text: entry.value.toString(),
                      isSelected: _answers[_currentQuestionIndex] ==
                          entry.value.toString(),
                      onTap: () {
                        setState(() {
                          _answers[_currentQuestionIndex] =
                              entry.value.toString();
                        });
                      },
                      isDark: isDark,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (_currentQuestionIndex > 0)
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _currentQuestionIndex--;
                          });
                        },
                        child: Text(
                          'السابق',
                          style: GoogleFonts.cairo(),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    if (_currentQuestionIndex < questions.length - 1)
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _currentQuestionIndex++;
                          });
                        },
                        child: Text(
                          'التالي',
                          style: GoogleFonts.cairo(),
                        ),
                      )
                    else
                      ElevatedButton(
                        onPressed: _submitExam,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                        child: Text(
                          'تسليم الامتحان',
                          style: GoogleFonts.cairo(),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultScreen() {
    final questions = widget.exam.questions ?? [];
    int correctAnswers = 0;
    int totalQuestions = questions.length;

    for (int i = 0; i < questions.length; i++) {
      final q = questions[i];
      final correct = q['correctAnswer'] as String?;
      final userAnswer = _answers[i];
      if (correct != null && userAnswer == correct) {
        correctAnswers++;
      }
    }

    final score = totalQuestions > 0
        ? (correctAnswers / totalQuestions) * 100
        : 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: score >= 60
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                score >= 60
                    ? Icons.emoji_events_rounded
                    : Icons.sentiment_dissatisfied_rounded,
                size: 60,
                color: score >= 60 ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'النتيجة',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${score.toStringAsFixed(1)}%',
              style: GoogleFonts.cairo(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: score >= 60 ? AppColors.success : AppColors.error,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$correctAnswers من $totalQuestions إجابات صحيحة',
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.textSecondDark
                    : AppColors.textSecondLight,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check_rounded),
              label: Text(
                'رجوع',
                style: GoogleFonts.cairo(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitExam() {
    final questions = widget.exam.questions ?? [];
    final total = questions.length;
    final answered = _answers.length;

    if (answered < total) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            'تنبيه',
            style: GoogleFonts.cairo(fontWeight: FontWeight.w700),
          ),
          content: Text(
            'لقد أجبت على $answered من $total سؤالاً. هل تريد تسليم الامتحان؟',
            style: GoogleFonts.cairo(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('إلغاء', style: GoogleFonts.cairo()),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _isSubmitted = true;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
              ),
              child: Text('تسليم', style: GoogleFonts.cairo()),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _isSubmitted = true;
      });
    }
  }
}

class _OptionTile extends StatelessWidget {
  final int index;
  final String label;
  final String text;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDark;

  const _OptionTile({
    required this.index,
    required this.label,
    required this.text,
    required this.isSelected,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : isDark
                    ? AppColors.borderDark
                    : AppColors.borderLight,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  label,
                  style: GoogleFonts.cairo(
                    color: isSelected ? Colors.white : null,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}