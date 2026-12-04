import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/student_model.dart';
import '../models/examination_model.dart';

/// Service utama untuk operasi CRUD (Create, Read, Update, Delete) ke Cloud Firestore.
///
/// Struktur database yang digunakan adalah isolasi per akun (UID):
/// - `users/{uid}/students/{studentId}`     -> Data profil siswi
/// - `users/{uid}/examinations/{examId}`   -> Data pemeriksaan kesehatan bulanan
///
/// Dengan pola subkoleksi di bawah `users/{uid}`, setiap user yang login
/// hanya bisa melihat dan mengubah datanya sendiri (tidak bercampur dengan user lain).
class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Mengambil UID user yang sedang login saat ini.
  /// Jika belum login, lempar error agar operasi database tidak berjalan tanpa izin.
  String get _currentUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Pengguna belum login.');
    }
    return uid;
  }

  /// Referensi koleksi `students` milik user aktif (atau `uid` tertentu).
  CollectionReference<Map<String, dynamic>> _studentsCol([String? uid]) =>
      _firestore.collection('users').doc(uid ?? _currentUid).collection('students');

  /// Referensi koleksi `examinations` milik user aktif (atau `uid` tertentu).
  CollectionReference<Map<String, dynamic>> _examinationsCol([String? uid]) =>
      _firestore.collection('users').doc(uid ?? _currentUid).collection('examinations');

  // =================== CRUD DATA SISWI (STUDENTS) ===================

  /// READ (Realtime Stream): Mendengarkan daftar siswi milik user yang sedang login.
  /// Data otomatis terurut berdasarkan abjad `name`, dan UI akan langsung ter-update
  /// setiap kali ada penambahan, perubahan, atau penghapusan data di Firestore.
  Stream<List<StudentModel>> getStudentsStream([String? uid]) {
    return _studentsCol(uid)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList());
  }

  /// READ (Single): Mengambil 1 data siswi berdasarkan ID dokumennya.
  Future<StudentModel?> getStudent(String id) async {
    final doc = await _studentsCol().doc(id).get();
    if (!doc.exists) return null;
    return StudentModel.fromFirestore(doc);
  }

  /// CREATE: Menambahkan dokumen siswi baru ke Firestore.
  /// `add()` otomatis membuat ID dokumen acak yang unik, lalu mengembalikan ID tersebut.
  Future<String> addStudent(StudentModel student) async {
    final docRef = await _studentsCol().add(student.toMap());
    return docRef.id;
  }

  /// UPDATE: Memperbarui field data siswi yang sudah ada berdasarkan `student.id`.
  Future<void> updateStudent(StudentModel student) async {
    await _studentsCol().doc(student.id).update(student.toMap());
  }

  /// DELETE: Menghapus data siswi, foto Blob, sekaligus seluruh riwayat pemeriksaannya.
  /// Menggunakan `WriteBatch` agar semua penghapusan dieksekusi sekaligus secara atomik.
  Future<void> deleteStudent(String studentId) async {
    // 1. Hapus dokumen profil siswi dan foto Blob-nya
    await _studentsCol().doc(studentId).collection('evidence').doc('photo').delete();
    await _studentsCol().doc(studentId).delete();

    // 2. Cari semua dokumen pemeriksaan yang memiliki `studentId` sama, lalu hapus sekaligus
    final exams = await _examinationsCol().where('studentId', isEqualTo: studentId).get();
    final batch = _firestore.batch();
    for (var doc in exams.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // =================== FOTO SISWI (FIRESTORE BLOB) ===================

  /// Simpan foto siswi sebagai Firestore `Blob` di subkoleksi `evidence/photo`.
  /// Menggunakan fitur gratis Cloud Firestore tanpa perlu Firebase Storage.
  Future<void> saveStudentPhoto(String studentId, Uint8List bytes) async {
    await _studentsCol().doc(studentId).collection('evidence').doc('photo').set({
      'bytes': Blob(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Ambil bytes foto siswi dari Firestore `Blob`.
  Future<Uint8List?> getStudentPhoto(String studentId) async {
    final doc = await _studentsCol().doc(studentId).collection('evidence').doc('photo').get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null || data['bytes'] == null) return null;
    return (data['bytes'] as Blob).bytes;
  }

  // =================== CRUD PEMERIKSAAN (EXAMINATIONS) ===================

  /// CREATE / UPDATE (Upsert): Menyimpan atau memperbarui pemeriksaan bulanan siswi.
  ///
  /// Logic penting:
  /// ID dokumen dibuat dengan format `${studentId}_${year}_$month` (contoh: `abc123_2026_12`).
  /// Dengan `SetOptions(merge: true)`:
  /// - Jika pemeriksaan bulan tersebut belum ada -> dibuat dokumen baru.
  /// - Jika sudah ada -> data bulan tersebut diperbarui, sedangkan data bulan-bulan
  ///   sebelumnya tetap aman tersimpan karena ID dokumennya berbeda.
  Future<void> saveExamination(ExaminationModel exam) async {
    final docId = ExaminationModel.makeDocId(exam.studentId, exam.year, exam.month);
    await _examinationsCol().doc(docId).set(exam.toMap(), SetOptions(merge: true));
  }

  /// READ (Realtime Stream): Mengambil seluruh data pemeriksaan milik user aktif,
  /// diurutkan dari tanggal pemeriksaan terbaru ke terlama.
  Stream<List<ExaminationModel>> getAllExaminationsStream([String? uid]) {
    return _examinationsCol(uid)
        .orderBy('examinationDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ExaminationModel.fromFirestore(doc)).toList());
  }

  /// READ (Realtime Stream per Siswi): Mengambil riwayat pemeriksaan 1 siswi tertentu.
  /// Pengurutan dilakukan di sisi aplikasi (`list.sort`) agar tidak memerlukan
  /// composite index tambahan di Firestore Console.
  Stream<List<ExaminationModel>> getStudentExaminationsStream(String studentId, [String? uid]) {
    return _examinationsCol(uid)
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs.map((doc) => ExaminationModel.fromFirestore(doc)).toList();
          list.sort((a, b) => b.examinationDate.compareTo(a.examinationDate));
          return list;
        });
  }

  /// READ (Realtime Stream per Periode): Mengambil pemeriksaan pada bulan & tahun tertentu.
  Stream<List<ExaminationModel>> getExaminationsByPeriodStream(int year, int month, [String? uid]) {
    return _examinationsCol(uid)
        .where('year', isEqualTo: year)
        .where('month', isEqualTo: month)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ExaminationModel.fromFirestore(doc)).toList());
  }

  /// READ (Single): Mengambil 1 data pemeriksaan spesifik berdasarkan siswi, tahun, dan bulan.
  Future<ExaminationModel?> getExamination(String studentId, int year, int month) async {
    final docId = ExaminationModel.makeDocId(studentId, year, month);
    final doc = await _examinationsCol().doc(docId).get();
    if (!doc.exists) return null;
    return ExaminationModel.fromFirestore(doc);
  }
}
