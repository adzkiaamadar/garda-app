import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'core/theme_provider.dart';
import 'features/auth/auth_providers.dart';
import 'features/auth/login_page.dart';
import 'screens/main_shell.dart';

/// Root widget aplikasi Garda App.
/// Mengatur tema (Light/Dark/System) dan routing otomatis berdasarkan status login Firebase.
class GardaApp extends ConsumerWidget {
  const GardaApp({super.key, this.startupError});
  final Object? startupError;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    title: 'Garda App - Monitoring Kesehatan Asrama',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    darkTheme: AppTheme.darkTheme,
    themeMode: ref.watch(themeProvider).asData?.value ?? ThemeMode.system,
    home: startupError != null
        ? Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 64, color: Colors.orange),
                    const SizedBox(height: 16),
                    const Text(
                      'Firebase belum terhubung. Periksa konfigurasi google-services.json.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('$startupError', textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          )
        : ref
              .watch(sessionProvider)
              .when(
                loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
                error: (_, _) => const Scaffold(
                  body: Center(child: Text('Gagal membaca sesi. Mulai ulang aplikasi.')),
                ),
                data: (signedIn) => signedIn ? const MainShell() : const LoginPage(),
              ),
  );
}
