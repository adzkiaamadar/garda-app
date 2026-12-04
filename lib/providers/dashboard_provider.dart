import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student_model.dart';
import '../models/examination_model.dart';
import 'student_provider.dart';
import 'examination_provider.dart';

class DashboardStats {
  final int totalStudents;
  final int examinedThisMonth;
  final int unexaminedThisMonth;
  final List<StudentModel> unexaminedStudents;
  final List<ExaminationModel> recentExaminations;

  const DashboardStats({
    required this.totalStudents,
    required this.examinedThisMonth,
    required this.unexaminedThisMonth,
    required this.unexaminedStudents,
    required this.recentExaminations,
  });
}

final dashboardStatsProvider = Provider<AsyncValue<DashboardStats>>((ref) {
  final studentsAsync = ref.watch(studentsStreamProvider);
  final examsAsync = ref.watch(allExaminationsStreamProvider);
  final period = ref.watch(selectedPeriodProvider);

  if (studentsAsync is AsyncLoading || examsAsync is AsyncLoading) {
    return const AsyncLoading();
  }

  if (studentsAsync is AsyncError) {
    return AsyncError(studentsAsync.error!, studentsAsync.stackTrace!);
  }
  if (examsAsync is AsyncError) {
    return AsyncError(examsAsync.error!, examsAsync.stackTrace!);
  }

  final students = studentsAsync.value ?? [];
  final allExams = examsAsync.value ?? [];

  final periodExams = allExams.where((e) => e.year == period.year && e.month == period.month).toList();
  final examinedStudentIds = periodExams.map((e) => e.studentId).toSet();

  final unexaminedList = students.where((s) => !examinedStudentIds.contains(s.id)).toList();

  final recent = List<ExaminationModel>.from(allExams);
  recent.sort((a, b) => b.examinationDate.compareTo(a.examinationDate));

  return AsyncData(
    DashboardStats(
      totalStudents: students.length,
      examinedThisMonth: examinedStudentIds.length,
      unexaminedThisMonth: unexaminedList.length,
      unexaminedStudents: unexaminedList,
      recentExaminations: recent.take(5).toList(),
    ),
  );
});
