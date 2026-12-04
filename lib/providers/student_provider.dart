import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/auth_providers.dart';
import '../models/student_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Provider untuk mengakses operasi CRUD Firestore.
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// Provider untuk mengakses upload foto ke Firebase Storage.
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// Stream daftar seluruh siswi milik user yang sedang login.
///
/// Logic penting:
/// Provider ini memantau `uid` dari `currentUserProvider`.
/// - Jika `uid == null` (belum login/logout), kembalikan list kosong `[]` tanpa membuka koneksi Firestore.
/// - Jika `uid` berubah (ganti akun), Riverpod otomatis menutup stream lama dan membuka
///   stream baru khusus untuk `users/{uid}/students`.
final studentsStreamProvider = StreamProvider<List<StudentModel>>((ref) {
  final uid = ref.watch(currentUserProvider).asData?.value?.uid;
  if (uid == null) {
    return Stream.value([]);
  }
  final service = ref.watch(firestoreServiceProvider);
  return service.getStudentsStream(uid);
});

/// Mengambil bytes foto siswi dari Firestore Blob berdasarkan `studentId`.
final studentPhotoProvider = FutureProvider.family<Uint8List?, String>((ref, studentId) async {
  final uid = ref.watch(currentUserProvider).asData?.value?.uid;
  if (uid == null) return null;
  final service = ref.watch(firestoreServiceProvider);
  return service.getStudentPhoto(studentId);
});

/// Notifier untuk menyimpan kata kunci pencarian pada halaman Daftar Siswi.
class StudentSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

final studentSearchQueryProvider =
    NotifierProvider<StudentSearchQueryNotifier, String>(StudentSearchQueryNotifier.new);

/// Provider turunan (computed) yang menggabungkan `studentsStreamProvider` + `studentSearchQueryProvider`.
/// Setiap kali data siswi berubah ATAU user mengetik di search bar, daftar terfilter dihitung ulang otomatis.
final filteredStudentsProvider = Provider<AsyncValue<List<StudentModel>>>((ref) {
  final studentsAsync = ref.watch(studentsStreamProvider);
  final query = ref.watch(studentSearchQueryProvider).trim().toLowerCase();

  return studentsAsync.whenData((students) {
    if (query.isEmpty) return students;
    return students.where((s) {
      final matchName = s.name.toLowerCase().contains(query);
      final matchNis = s.nis.toLowerCase().contains(query);
      final matchGrade = s.grade.toLowerCase().contains(query);
      final matchRoom = s.room.toLowerCase().contains(query);
      return matchName || matchNis || matchGrade || matchRoom;
    }).toList();
  });
});
