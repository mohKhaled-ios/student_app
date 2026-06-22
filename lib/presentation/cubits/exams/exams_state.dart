// part of 'exams_cubit.dart';

// abstract class ExamsState extends Equatable {
//   const ExamsState();
//   @override
//   List<Object?> get props => [];
// }

// class ExamsInitial extends ExamsState {}

// class ExamsLoading extends ExamsState {}

// class ExamsLoaded extends ExamsState {
//   final List<ExamModel> exams;
//   const ExamsLoaded(this.exams);

//   // ✅ الحل النهائي - تجاهل الوقت تماماً
//   List<ExamModel> get upcoming {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);

//     return exams.where((e) {
//       // ✅ استخدام التاريخ فقط، تجاهل الوقت
//       final examDate = DateTime(e.date.year, e.date.month, e.date.day);

//       // ✅ الامتحان قادم إذا كان اليوم أو بعد اليوم
//       return examDate.isAtSameMomentAs(today) || examDate.isAfter(today);
//     }).toList()..sort((a, b) => a.date.compareTo(b.date));
//   }

//   // ✅ الحل النهائي - تجاهل الوقت تماماً
//   List<ExamModel> get past {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);

//     return exams.where((e) {
//       // ✅ استخدام التاريخ فقط، تجاهل الوقت
//       final examDate = DateTime(e.date.year, e.date.month, e.date.day);

//       // ✅ الامتحان سابق إذا كان قبل اليوم
//       return examDate.isBefore(today);
//     }).toList()..sort((a, b) => b.date.compareTo(a.date));
//   }

//   ExamModel? get nextExam => upcoming.isNotEmpty ? upcoming.first : null;

//   @override
//   List<Object?> get props => [exams];
// }

// class ExamsError extends ExamsState {
//   final String message;
//   const ExamsError(this.message);
//   @override
//   List<Object?> get props => [message];
// }
part of 'exams_cubit.dart';

abstract class ExamsState extends Equatable {
  const ExamsState();

  @override
  List<Object?> get props => [];
}

class ExamsInitial extends ExamsState {}

class ExamsLoading extends ExamsState {}

class ExamsLoaded extends ExamsState {
  final List<ExamModel> exams;

  const ExamsLoaded(this.exams);

  List<ExamModel> get upcoming {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return exams.where((e) {
      final examDate = DateTime(
        e.date.toLocal().year,
        e.date.toLocal().month,
        e.date.toLocal().day,
      );

      return examDate.isAtSameMomentAs(today) || examDate.isAfter(today);
    }).toList()..sort((a, b) => a.date.compareTo(b.date));
  }

  List<ExamModel> get past {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return exams.where((e) {
      final examDate = DateTime(
        e.date.toLocal().year,
        e.date.toLocal().month,
        e.date.toLocal().day,
      );

      return examDate.isBefore(today);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  ExamModel? get nextExam => upcoming.isNotEmpty ? upcoming.first : null;

  @override
  List<Object?> get props => [exams];
}

class ExamsError extends ExamsState {
  final String message;

  const ExamsError(this.message);

  @override
  List<Object?> get props => [message];
}
