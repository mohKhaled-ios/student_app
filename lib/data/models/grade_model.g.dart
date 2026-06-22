// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grade_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GradeModelAdapter extends TypeAdapter<GradeModel> {
  @override
  final int typeId = 2;

  @override
  GradeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GradeModel(
      id: fields[0] as String,
      examId: fields[1] as String?,
      examTitle: fields[2] as String?,
      subjectId: fields[3] as String?,
      subjectName: fields[4] as String?,
      marksObtained: fields[5] as double,
      totalMarks: fields[6] as double,
      grade: fields[7] as String,
      comments: fields[8] as String?,
      examDate: fields[9] as DateTime?,
      subjectCode: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, GradeModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.examId)
      ..writeByte(2)
      ..write(obj.examTitle)
      ..writeByte(3)
      ..write(obj.subjectId)
      ..writeByte(4)
      ..write(obj.subjectName)
      ..writeByte(5)
      ..write(obj.marksObtained)
      ..writeByte(6)
      ..write(obj.totalMarks)
      ..writeByte(7)
      ..write(obj.grade)
      ..writeByte(8)
      ..write(obj.comments)
      ..writeByte(9)
      ..write(obj.examDate)
      ..writeByte(10)
      ..write(obj.subjectCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GradeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
