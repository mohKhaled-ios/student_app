// part of 'grades_cubit.dart';

// abstract class GradesState extends Equatable {
//   const GradesState();
//   @override
//   List<Object?> get props => [];
// }

// class GradesInitial extends GradesState {}

// class GradesLoading extends GradesState {}

// class GradesLoaded extends GradesState {
//   final List<GradeModel> grades;
//   final double average; // المتوسط العام (0-100)

//   const GradesLoaded({required this.grades, required this.average});

//   // تصفية الدرجات حسب المادة
//   List<GradeModel> bySubject(String subjectId) =>
//       grades.where((g) => g.subjectId == subjectId).toList();

//   @override
//   List<Object?> get props => [grades, average];
// }

// class GradesError extends GradesState {
//   final String message;
//   const GradesError(this.message);
//   @override
//   List<Object?> get props => [message];
// }
part of 'grades_cubit.dart';

abstract class GradesState extends Equatable {
  const GradesState();
  @override
  List<Object?> get props => [];
}

class GradesInitial extends GradesState {}

class GradesLoading extends GradesState {}

class GradesLoaded extends GradesState {
  final List<GradeModel> grades;
  final double average;

  const GradesLoaded({required this.grades, required this.average});

  List<GradeModel> bySubject(String subjectId) =>
      grades.where((g) => g.subjectId == subjectId).toList();

  @override
  List<Object?> get props => [grades, average];
}

class GradesError extends GradesState {
  final String message;
  const GradesError(this.message);
  @override
  List<Object?> get props => [message];
}
