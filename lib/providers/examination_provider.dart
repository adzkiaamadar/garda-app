import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_providers.dart';
import '../models/examination_model.dart';
import 'student_provider.dart';

/// Stream seluruh data pemeriksaan milik user aktif (hanya aktif ketika user sudah login)
final allExaminationsStreamProvider = StreamProvider<List<ExaminationModel>>((ref) {
  final uid = ref.watch(currentUserProvider).asData?.value?.uid;
  if (uid == null) {
    return Stream.value([]);
  }
  final service = ref.watch(firestoreServiceProvider);
  return service.getAllExaminationsStream(uid);
});

/// Stream pemeriksaan riwayat siswi tertentu milik user aktif
final studentExaminationsProvider = StreamProvider.family<List<ExaminationModel>, String>((ref, studentId) {
  final uid = ref.watch(currentUserProvider).asData?.value?.uid;
  if (uid == null) {
    return Stream.value([]);
  }
  final service = ref.watch(firestoreServiceProvider);
  return service.getStudentExaminationsStream(studentId, uid);
});

/// Periode terpilih saat ini
class PeriodState {
  final int month;
  final int year;

  const PeriodState({required this.month, required this.year});

  String get displayName {
    const monthNames = [
      '',
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final m = (month >= 1 && month <= 12) ? monthNames[month] : 'Bulan $month';
    return '$m $year';
  }
}

class SelectedPeriodNotifier extends Notifier<PeriodState> {
  @override
  PeriodState build() {
    final now = DateTime.now();
    return PeriodState(month: now.month, year: now.year);
  }

  void setPeriod(int month, int year) {
    state = PeriodState(month: month, year: year);
  }
}

final selectedPeriodProvider =
    NotifierProvider<SelectedPeriodNotifier, PeriodState>(SelectedPeriodNotifier.new);

final examinationsBySelectedPeriodProvider = Provider<AsyncValue<List<ExaminationModel>>>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  final allExamsAsync = ref.watch(allExaminationsStreamProvider);

  return allExamsAsync.whenData((exams) {
    return exams.where((e) => e.year == period.year && e.month == period.month).toList();
  });
});
