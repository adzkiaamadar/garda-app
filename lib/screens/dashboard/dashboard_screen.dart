import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../core/theme_picker.dart';
import '../../features/auth/auth_providers.dart';
import '../../features/auth/auth_repository.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/examination_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/student_avatar.dart';
import '../examinations/examination_form_screen.dart';
import '../students/student_list_screen.dart';
import '../history/health_history_screen.dart';

/// Halaman Dashboard utama dengan desain Bento Grid yang beradaptasi
/// otomatis untuk Light Mode dan Dark Mode.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _showProfileSheet(
    BuildContext context,
    WidgetRef ref, {
    required String displayName,
    required String email,
  }) {
    final scheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: context.gradients.primaryBlue,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email.isNotEmpty
                              ? email
                              : 'Akun Pengurus Asrama',
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              Divider(color: scheme.outlineVariant),
              const SizedBox(height: 16),

              // Tombol logout.
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.statusUnchecked,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text(
                    'Keluar Akun',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () async {
                    // Tutup Profile Sheet.
                    Navigator.of(ctx).pop();

                    // Dialog konfirmasi logout.
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) {
                        return AlertDialog(
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.statusUnchecked,
                            size: 32,
                          ),
                          title: const Text('Konfirmasi Keluar'),
                          content: const Text(
                            'Apakah kamu yakin ingin keluar dari akun?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(dialogContext, false);
                              },
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    AppColors.statusUnchecked,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () {
                                Navigator.pop(dialogContext, true);
                              },
                              child: const Text('Ya, Keluar'),
                            ),
                          ],
                        );
                      },
                    );

                    // Jika pengguna memilih Batal.
                    if (confirm != true) return;

                    try {
                      // Logout Firebase.
                      await ref
                          .read(authRepositoryProvider)
                          .signOut();

                      // Bersihkan state pencarian dan periode.
                      ref.invalidate(studentSearchQueryProvider);
                      ref.invalidate(selectedPeriodProvider);

                      // Tidak perlu Navigator ke Login.
                      // sessionProvider menangani perpindahan halaman.
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal keluar: $e'),
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final period = ref.watch(selectedPeriodProvider);
    final user = ref.watch(currentUserProvider).asData?.value;
    final userEmail = user?.email ?? '';
    final displayName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!.trim()
        : (userEmail.isNotEmpty ? userEmail.split('@').first : 'Ustadzah');
    final scheme = Theme.of(context).colorScheme;
    final gradients = context.gradients;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(studentsStreamProvider);
            ref.invalidate(allExaminationsStreamProvider);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // 1. Header Atas: Profil (tap untuk Profile Sheet & Logout) + ThemePicker (Light/Dark)
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _showProfileSheet(
                        context,
                        ref,
                        displayName: displayName,
                        email: userEmail,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                gradient: gradients.primaryBlue,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: gradients.primaryGlow,
                              ),
                              child: Image.asset(
                                'assets/images/garda_login.png',
                                width: 34,
                                height: 34,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Keasramaan Akhwat',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          displayName,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: scheme.onSurface,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const ThemePicker(),
                ],
              ),
              const SizedBox(height: 20),

              // 2. Greeting Modern (Tanpa Kotak Background) + Pemilih Periode
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PopupMenuButton<int>(
                    tooltip: 'Ganti Periode Bulan',
                    onSelected: (month) {
                      ref.read(selectedPeriodProvider.notifier).setPeriod(month, period.year);
                    },
                    itemBuilder: (ctx) {
                      const months = [
                        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
                        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
                      ];
                      return List.generate(12, (index) {
                        return PopupMenuItem<int>(
                          value: index + 1,
                          child: Text(
                            '${months[index]} ${period.year}',
                            style: TextStyle(
                              fontWeight: period.month == index + 1 ? FontWeight.bold : FontWeight.normal,
                              color: period.month == index + 1 ? AppColors.primaryBlue : null,
                            ),
                          ),
                        );
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 13,
                            color: AppColors.primaryBlue,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Periode ${period.displayName}',
                            style: const TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.primaryBlue,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Assalamu’alaikum,\n$displayName 👋',
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pantau kondisi kesehatan siswi & buat poster laporan otomatis.',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Search Bar di atas Kartu Bento Utama
              TextField(
                onChanged: (val) => ref.read(studentSearchQueryProvider.notifier).setQuery(val),
                decoration: InputDecoration(
                  hintText: 'Cari siswi atau kamar...',
                  prefixIcon: Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                  suffixIcon: IconButton(
                    tooltip: 'Lihat Semua Siswi',
                    icon: Icon(Icons.tune_rounded, color: scheme.onSurfaceVariant),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const StudentListScreen()),
                      );
                    },
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 3. Bento Grid Statistik & Ringkasan Kesehatan
              statsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Gagal memuat statistik: $err'),
                  ),
                ),
                data: (stats) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 2 Kartu Bento Utama (Total Siswi & Sudah Diperiksa)
                      Row(
                        children: [
                          Expanded(
                            child: _BentoStatCard(
                              title: 'Total Siswi',
                              value: '${stats.totalStudents}',
                              icon: Icons.people_alt_rounded,
                              isPrimaryBlue: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const StudentListScreen()),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _BentoStatCard(
                              title: 'Sudah Diperiksa',
                              value: '${stats.examinedThisMonth}',
                              icon: Icons.verified_rounded,
                              isPrimaryBlue: false,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const HealthHistoryScreen()),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Ringkasan Kesehatan (Matte Card 3 Kolom)
                      Text(
                        'Ringkasan Kesehatan',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                        decoration: BoxDecoration(
                          gradient: gradients.matteCard,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            children: [
                              Expanded(
                                child: _OverviewItem(
                                  badgeColor: AppColors.statusIdeal,
                                  icon: Icons.check_rounded,
                                  label: 'Sudah Cek',
                                  count: '${stats.examinedThisMonth}',
                                ),
                              ),
                              VerticalDivider(color: scheme.outlineVariant, thickness: 1, width: 16),
                              Expanded(
                                child: _OverviewItem(
                                  badgeColor: AppColors.statusUnchecked,
                                  icon: Icons.close_rounded,
                                  label: 'Belum Cek',
                                  count: '${stats.unexaminedThisMonth}',
                                ),
                              ),
                              VerticalDivider(color: scheme.outlineVariant, thickness: 1, width: 16),
                              Expanded(
                                child: _OverviewItem(
                                  badgeColor: AppColors.primaryBlue,
                                  icon: Icons.groups_rounded,
                                  label: 'Total',
                                  count: '${stats.totalStudents}',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // 4. Daftar Siswi yang Belum Diperiksa Bulan Ini
              statsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (stats) {
                  final q = ref.watch(studentSearchQueryProvider).trim().toLowerCase();
                  final filteredUnexamined = q.isEmpty
                      ? stats.unexaminedStudents
                      : stats.unexaminedStudents.where((s) {
                          return s.name.toLowerCase().contains(q) ||
                              s.room.toLowerCase().contains(q) ||
                              s.grade.toLowerCase().contains(q) ||
                              s.nis.toLowerCase().contains(q);
                        }).toList();

                  if (filteredUnexamined.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Perlu Diperiksa Bulan Ini',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.statusWatch.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${stats.unexaminedStudents.length} Siswi',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.statusWatch,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...filteredUnexamined.take(4).map((student) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: gradients.matteCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  StudentAvatar(
                                    studentId: student.id,
                                    photoUrl: student.photoUrl,
                                    name: student.name,
                                    radius: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          student.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: scheme.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${student.grade} • Kamar ${student.room}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  FilledButton.tonalIcon(
                                    icon: const Icon(Icons.add_rounded, size: 16),
                                    label: const Text('Input'),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => ExaminationFormScreen(initialStudent: student),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              Divider(height: 20, color: scheme.outlineVariant),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'NIS ${student.nis}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: scheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.pending_actions_rounded,
                                        size: 15,
                                        color: AppColors.statusWatch,
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Belum Cek',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.statusWatch,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BentoStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isPrimaryBlue;
  final VoidCallback? onTap;

  const _BentoStatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.isPrimaryBlue = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gradients = context.gradients;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 148,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: isPrimaryBlue ? gradients.primaryBlue : gradients.matteCard,
          border: Border.all(
            color: isPrimaryBlue
                ? Colors.white.withValues(alpha: 0.16)
                : scheme.outlineVariant,
          ),
          boxShadow: isPrimaryBlue ? gradients.primaryGlow : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: isPrimaryBlue
                        ? Colors.white.withValues(alpha: 0.18)
                        : AppColors.primaryBlue.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    icon,
                    color: isPrimaryBlue ? Colors.white : AppColors.primaryBlue,
                    size: 22,
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isPrimaryBlue
                        ? Colors.white
                        : (isDark ? const Color(0xFF0C0D10) : scheme.surfaceContainerHighest),
                  ),
                  child: Icon(
                    Icons.north_east_rounded,
                    size: 16,
                    color: isPrimaryBlue ? const Color(0xFF0F172A) : scheme.onSurface,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isPrimaryBlue ? Colors.white.withValues(alpha: 0.85) : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: isPrimaryBlue ? Colors.white : scheme.onSurface,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewItem extends StatelessWidget {
  final Color badgeColor;
  final IconData icon;
  final String label;
  final String count;

  const _OverviewItem({
    required this.badgeColor,
    required this.icon,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 12, color: badgeColor),
            ),
            const SizedBox(width: 6),
            Text(
              count,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
