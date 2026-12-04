// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// import 'login_header.dart';
// import 'login_fields.dart';
// import 'auth_repository.dart';
// import '../../core/surface_card.dart';
// import '../../core/enter_motion.dart';

// class LoginPage extends ConsumerStatefulWidget {
//   const LoginPage({super.key});
//   @override
//   ConsumerState<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends ConsumerState<LoginPage> {
//   final email = TextEditingController(), password = TextEditingController();
//   bool busy = false;
//   String? error;

//   @override
//   void dispose() {
//     email.dispose();
//     password.dispose();
//     super.dispose();
//   }

//   String _mapAuthError(FirebaseAuthException e) {
//     switch (e.code) {
//       case 'invalid-email':
//         return 'Format email tidak valid.';
//       case 'user-not-found':
//       case 'wrong-password':
//       case 'invalid-credential':
//         return 'Email atau kata sandi salah.';
//       case 'user-disabled':
//         return 'Akun ini telah dinonaktifkan.';
//       case 'too-many-requests':
//         return 'Terlalu banyak percobaan login. Coba lagi nanti.';
//       case 'network-request-failed':
//         return 'Koneksi internet bermasalah. Periksa jaringan kamu.';
//       default:
//         return 'Login gagal (${e.code}). Periksa akun dan koneksi kamu.';
//     }
//   }

//   Future<void> login() async {
//     final trimmedEmail = email.text.trim();
//     final rawPassword = password.text;

//     if (trimmedEmail.isEmpty || rawPassword.isEmpty) {
//       setState(() => error = 'Email dan kata sandi wajib diisi.');
//       return;
//     }

//     setState(() {
//       busy = true;
//       error = null;
//     });
//     try {
//       await ref.read(authRepositoryProvider).signIn(trimmedEmail, rawPassword);
//     } on FirebaseAuthException catch (e) {
//       if (mounted) setState(() => error = _mapAuthError(e));
//     } catch (_) {
//       if (mounted) setState(() => error = 'Belum bisa masuk. Coba lagi.');
//     } finally {
//       if (mounted) setState(() => busy = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//     body: EnterMotion(
//       child: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(28),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 430),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const LoginHeader(),
//                   SurfaceCard(
//                     child: LoginFields(
//                       email: email,
//                       password: password,
//                       onSubmitted: busy ? null : login,
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   if (error != null)
//                     Padding(
//                       padding: const EdgeInsets.only(bottom: 16),
//                       child: Row(
//                         children: [
//                           const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               error!,
//                               style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w500),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   SizedBox(
//                     width: double.infinity,
//                     height: 56,
//                     child: FilledButton(
//                       onPressed: busy ? null : login,
//                       child: Text(busy ? 'Menghubungkan…' : 'Masuk →'),
//                     ),
//                   ),
//                   const SizedBox(height: 18),
//                   Text(
//                     'Belum punya akun? Hubungi admin asrama.',
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Theme.of(context).colorScheme.onSurfaceVariant,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }



import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:klock_app/core/theme.dart';
import 'garda_logo_header.dart';
import 'garda_pill_input.dart';
import 'auth_repository.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();

  bool busy = false;
  bool hidden = true;
  String? error;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';

      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan login. Coba lagi nanti.';

      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Periksa jaringan kamu.';

      case 'operation-not-allowed':
        return 'Login Email/Password belum diaktifkan di Firebase.';

      default:
        return 'Login gagal (${e.code}). Periksa akun dan koneksi kamu.';
    }
  }

  // Backend Firebase tetap dipertahankan.
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final trimmedEmail = email.text.trim();
    final rawPassword = password.text;

    setState(() {
      busy = true;
      error = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(trimmedEmail, rawPassword);
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => error = _mapAuthError(e));
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = 'Belum bisa masuk. Coba lagi.');
      }

      debugPrint('Login error: $e');
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  void _showInfoSheet(String title, String message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkSurfaceNav,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkTextMuted,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              title,
              style: const TextStyle(
                color: AppColors.darkTextPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              style: const TextStyle(
                color: AppColors.darkTextSecondary,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text('Mengerti'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: Stack(
        children: [
          // Background cahaya biru.
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BlueMeshGlowPainter(),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        //const SizedBox(height: 20),
                        const GardaLogoHeader(),
                        const SizedBox(height: 60),
                        const Text(
                          'Masuk ke Akun',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.darkTextPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.6,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Khusus Musyrifah & Pembina Asrama',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.darkTextSecondary,
                            fontSize: 13.5,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Input email.
                        GardaPillInput(
                          controller: email,
                          hintText: 'Email',
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email wajib diisi.';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Input password.
                        GardaPillInput(
                          controller: password,
                          hintText: 'Kata sandi',
                          obscureText: hidden,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Kata sandi wajib diisi.';
                            }

                            return null;
                          },
                          suffixIcon: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  hidden = !hidden;
                                });
                              },
                              icon: Icon(
                                hidden
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.darkTextSecondary,
                                size: 20,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Lupa kata sandi.
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () => _showInfoSheet(
                              'Lupa Kata Sandi?',
                              'Silakan hubungi Admin Asrama untuk melakukan reset kata sandi akun Musyrifah atau Pembina.',
                            ),
                            child: const Text(
                              'Lupa kata sandi?',
                              style: TextStyle(
                                color: AppColors.accentBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),

                        // Pesan error Firebase.
                        if (error != null) ...[
                          const SizedBox(height: 18),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: errorColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: errorColor.withValues(alpha: 0.30),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: errorColor,
                                  size: 19,
                                ),

                                const SizedBox(width: 9),

                                Expanded(
                                  child: Text(
                                    error!,
                                    style: TextStyle(
                                      color: errorColor,
                                      fontSize: 12.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 32),

                        // Tombol login Firebase.
                        Container(
                          width: double.infinity,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryBlueGradient,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withValues(
                                  alpha: 0.30,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: busy ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              disabledBackgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              disabledForegroundColor: Colors.white70,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: busy
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Masuk',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Hubungi admin.
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            const Text(
                              'Belum terdaftar? ',
                              style: TextStyle(
                                color: AppColors.darkTextPrimary,
                                fontSize: 13,
                              ),
                            ),

                            GestureDetector(
                              onTap: () => _showInfoSheet(
                                'Pendaftaran Akun Baru',
                                'Pembuatan akun Asrama Health dilakukan oleh Admin Asrama. Silakan hubungi admin untuk aktivasi akun.',
                              ),
                              child: const Text(
                                'Hubungi Admin Asrama',
                                style: TextStyle(
                                  color: AppColors.accentBlue,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 28),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Background glow biru.
class _BlueMeshGlowPainter extends CustomPainter {
  const _BlueMeshGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final leftBluePaint = Paint()
      ..color = AppColors.primaryBlue.withValues(alpha: 0.65)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        95,
      );

    canvas.drawCircle(
      Offset(w * 0.22, h * 0.14),
      w * 0.52,
      leftBluePaint,
    );

    final rightHighlightPaint = Paint()
      ..color = AppColors.accentBlue.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        105,
      );

    canvas.drawCircle(
      Offset(w * 0.82, h * 0.10),
      w * 0.46,
      rightHighlightPaint,
    );

    final topSparkPaint = Paint()
      ..color = AppColors.accentBlue.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(
        BlurStyle.normal,
        85,
      );

    canvas.drawCircle(
      Offset(w * 0.90, h * 0.03),
      w * 0.30,
      topSparkPaint,
    );

    final fadePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.32, 0.56, 1.0],
        colors: [
          Colors.transparent,
          AppColors.darkBackground.withValues(alpha: 0.20),
          AppColors.darkBackground.withValues(alpha: 0.92),
          AppColors.darkBackground,
        ],
      ).createShader(
        Rect.fromLTWH(0, 0, w, h),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      fadePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
