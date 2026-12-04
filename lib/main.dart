import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';

Future<void> main() async {
  // Memastikan binding widget Flutter siap sebelum menjalankan kode async
  WidgetsFlutterBinding.ensureInitialized();

  // Mengaktifkan format tanggal bahasa Indonesia ('id') untuk package intl
  await initializeDateFormatting('id');

  Object? startupError;
  try {
    // Menghubungkan aplikasi dengan project Firebase sesuai konfigurasi google-services.json
    await Firebase.initializeApp();
    debugPrint('Firebase berhasil terhubung!');
    debugPrint('Project ID: ${Firebase.app().options.projectId}');
  } catch (error) {
    startupError = error;
  }

  // ProviderScope membungkus seluruh aplikasi agar state management Riverpod bisa bekerja
  runApp(ProviderScope(child: KlockApp(startupError: startupError)));
}
