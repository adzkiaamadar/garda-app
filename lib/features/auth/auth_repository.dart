import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider untuk menyediakan instance [AuthRepository] ke seluruh aplikasi.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(FirebaseAuth.instance),
);

/// Repository yang menangani autentikasi Firebase (Login, Pantau Sesi, dan Logout).
class AuthRepository {
  AuthRepository(this.auth);
  final FirebaseAuth auth;

  /// Masuk menggunakan Email dan Kata Sandi yang terdaftar di Firebase Authentication.
  /// Jika gagal (salah sandi, email tidak ditemukan, dll.), FirebaseAuthException
  /// dilempar agar UI (LoginPage) dapat menampilkan pesan error yang sesuai.
  Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Mendengarkan perubahan status login secara realtime (`authStateChanges`).
  /// Stream ini otomatis memancarkan objek `User` saat login dan `null` saat logout.
  Stream<User?> watchSession() {
    return auth.authStateChanges();
  }

  /// Mengambil nama tampilan user aktif (displayName -> prefix email -> fallback 'Siswi').
  String get studentName {
    final user = auth.currentUser;
    return user?.displayName ?? user?.email?.split('@').first ?? 'Siswi';
  }

  /// Mengakhiri sesi login di Firebase Authentication.
  Future<void> signOut() async {
    await auth.signOut();
  }
}
