import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Service untuk mengunggah foto profil siswi ke Firebase Storage.
/// File disimpan di folder khusus milik user: `users/{uid}/students/{fileName}`.
class StorageService {
  StorageService({
    FirebaseStorage? storage,
    FirebaseAuth? auth,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  /// Mengunggah byte gambar ke Firebase Storage lalu mengembalikan URL download-nya.
  ///
  /// Fallback logic: jika Firebase Storage gagal (misalnya bucket belum aktif atau
  /// koneksi bermasalah), gambar otomatis dikonversi menjadi Data URI Base64
  /// agar data foto tetap bisa disimpan di Firestore tanpa membuat aplikasi error.
  Future<String> uploadStudentPhoto({
    required String studentId,
    required Uint8List bytes,
    String fileExtension = 'jpg',
  }) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        throw StateError('Pengguna belum login.');
      }

      // Nama file dibuat unik memakai timestamp agar tidak menimpa foto lama
      final fileName = 'student_${studentId}_${DateTime.now().millisecondsSinceEpoch}.$fileExtension';
      final ref = _storage.ref().child('users').child(uid).child('students').child(fileName);

      // Upload bytes gambar dengan tipe konten JPEG
      final uploadTask = ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint('Firebase Storage upload notice/fallback: $e');
      final base64String = base64Encode(bytes);
      return 'data:image/jpeg;base64,$base64String';
    }
  }

  /// Helper untuk mengunggah foto langsung dari objek `File` lokal.
  Future<String> uploadStudentPhotoFromFile({
    required String studentId,
    required File file,
  }) async {
    final bytes = await file.readAsBytes();
    return uploadStudentPhoto(studentId: studentId, bytes: bytes);
  }
}
