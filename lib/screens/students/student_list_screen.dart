import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/student_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/student_avatar.dart';
import 'student_form_screen.dart';
import '../history/health_history_screen.dart';

/// Halaman Daftar Siswi Asrama dengan header modern, Bento summary (Total Siswi & Belum Foto),
/// search bar, serta EmptyStateCard yang konsisten.
class StudentListScreen extends ConsumerWidget {
  const StudentListScreen({super.key});

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, StudentModel student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Siswi'),
        content: Text(
          'Apakah Anda yakin ingin menghapus data siswi "${student.name}" (NIS: ${student.nis})?\n\nSemua riwayat pemeriksaan terkait juga akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.statusUnchecked),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await ref.read(firestoreServiceProvider).deleteStudent(student.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Siswi ${student.name} berhasil dihapus'),
                      backgroundColor: AppColors.statusUnchecked,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menghapus: $e')),
                  );
                }
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allStudentsAsync = ref.watch(studentsStreamProvider);
    final filteredStudentsAsync = ref.watch(filteredStudentsProvider);
    final searchQuery = ref.watch(studentSearchQueryProvider);
    final scheme = Theme.of(context).colorScheme;
    final gradients = context.gradients;

    final allStudents = allStudentsAsync.asData?.value ?? [];
    final totalCount = allStudents.length;
    final unexaminedCount = ref.watch(dashboardStatsProvider).asData?.value.unexaminedThisMonth ?? 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Data Siswi',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Daftar sekali • Otomatis tersimpan',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: gradients.primaryBlue,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: gradients.primaryGlow,
                    ),
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const StudentFormScreen()),
                        );
                      },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text(
                        'Siswi Baru',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Search Bar Rounded Pill
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Cari nama, NIS, atau kamar...',
                  prefixIcon: Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () => ref.read(studentSearchQueryProvider.notifier).setQuery(''),
                        )
                      : Icon(Icons.tune_rounded, color: scheme.onSurfaceVariant),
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
                onChanged: (val) => ref.read(studentSearchQueryProvider.notifier).setQuery(val),
              ),
            ),

            // 3. Bento Summary (Total Siswi & Belum Foto)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: _StudentSummaryCard(
                      title: 'Total Siswi',
                      value: '$totalCount',
                      icon: Icons.people_alt_rounded,
                      isPrimaryBlue: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StudentSummaryCard(
                      title: 'Belum Cek',
                      value: '$unexaminedCount',
                      icon: Icons.pending_actions_rounded,
                      isPrimaryBlue: false,
                    ),
                  ),
                ],
              ),
            ),

            // 4. Daftar Siswi
            Expanded(
              child: filteredStudentsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: AppColors.statusUnchecked),
                        const SizedBox(height: 12),
                        Text('Terjadi kesalahan memuat data: $err'),
                      ],
                    ),
                  ),
                ),
                data: (students) {
                  if (students.isEmpty) {
                    final isSearching = searchQuery.isNotEmpty;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      child: EmptyStateCard(
                        icon: isSearching ? Icons.search_off_rounded : Icons.people_outline_rounded,
                        title: isSearching ? 'Tidak Ditemukan' : 'Belum Ada Data Siswi',
                        subtitle: isSearching
                            ? 'Tidak ada siswi yang cocok dengan pencarian "$searchQuery".'
                            : 'Tambahkan data siswi asrama pertama untuk mulai memantau kesehatan.',
                        actionLabel: isSearching ? null : 'Tambah Siswi Pertama',
                        onAction: isSearching
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const StudentFormScreen()),
                                );
                              },
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      final hasPhoto = student.photoUrl != null && student.photoUrl!.trim().isNotEmpty;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          gradient: gradients.matteCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: scheme.outlineVariant),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => HealthHistoryScreen(student: student),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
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
                                      IconButton(
                                        tooltip: 'Edit Siswi',
                                        icon: Icon(Icons.edit_outlined, size: 20, color: scheme.onSurfaceVariant),
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => StudentFormScreen(student: student),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        tooltip: 'Hapus Siswi',
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 20,
                                          color: AppColors.statusUnchecked,
                                        ),
                                        onPressed: () => _showDeleteConfirmation(context, ref, student),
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
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            hasPhoto ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                                            size: 15,
                                            color: hasPhoto ? AppColors.statusIdeal : AppColors.statusWatch,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            hasPhoto ? 'Foto Lengkap' : 'Belum Foto',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: hasPhoto ? AppColors.statusIdeal : AppColors.statusWatch,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isPrimaryBlue;

  const _StudentSummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.isPrimaryBlue,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final gradients = context.gradients;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 122,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  color: isPrimaryBlue
                      ? Colors.white.withValues(alpha: 0.18)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                ),
                child: Icon(
                  icon,
                  color: isPrimaryBlue ? Colors.white : scheme.onSurfaceVariant,
                  size: 19,
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPrimaryBlue
                      ? Colors.white
                      : (isDark ? const Color(0xFF0C0D10) : scheme.surfaceContainerHighest),
                ),
                child: Icon(
                  Icons.north_east_rounded,
                  size: 14,
                  color: isPrimaryBlue ? AppColors.primaryBlue : scheme.onSurface,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isPrimaryBlue ? Colors.white.withValues(alpha: 0.85) : scheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isPrimaryBlue ? Colors.white : scheme.onSurface,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
