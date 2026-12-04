
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // Memastikan binding widget Flutter siap
  WidgetsFlutterBinding.ensureInitialized();

  // Format tanggal bahasa Indonesia
  await initializeDateFormatting('id');

  Object? startupError;

  try {
    // Inisialisasi Firebase untuk Android, iOS, dan Web
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('Firebase berhasil terhubung!');
    debugPrint('Project ID: ${Firebase.app().options.projectId}');
  } catch (error) {
    startupError = error;
    debugPrint('Firebase gagal terhubung: $error');
  }

  // Menjalankan aplikasi dengan Riverpod
  runApp(
    ProviderScope(
      child: GardaApp(startupError: startupError),
    ),
  );
}
