import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_repository.dart';

/// Memantau objek `User?` yang sedang login secara realtime.
/// Digunakan oleh provider data (siswi & pemeriksaan) untuk mengambil `uid` aktif.
final currentUserProvider = StreamProvider<User?>(
  (ref) => ref.watch(authRepositoryProvider).watchSession(),
);

/// Memantau status apakah user sudah login (`true`) atau belum (`false`).
/// Digunakan di `app.dart` untuk menentukan apakah menampilkan `MainShell` atau `LoginPage`.
final sessionProvider = StreamProvider<bool>(
  (ref) => ref.watch(authRepositoryProvider).watchSession().map((user) => user != null),
);

/// Menyediakan nama user aktif dan otomatis ter-update saat sesi berubah.
final studentNameProvider = Provider<String>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(authRepositoryProvider).studentName;
});

/// Fungsi helper untuk logout langsung dari widget.
Future<void> signOut() => AuthRepository(FirebaseAuth.instance).signOut();
