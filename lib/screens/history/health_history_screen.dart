import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/student_model.dart';
import '../../models/examination_model.dart';
import '../../providers/student_provider.dart';
import '../../providers/examination_provider.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/health_trend_chart.dart';
import '../../widgets/student_avatar.dart';
import '../examinations/examination_form_screen.dart';
import '../poster/poster_generator_screen.dart';

/// Halaman Riwayat Perkembangan Kesehatan per Siswi.
/// Menampilkan grafik tren berat badan, komparasi antarbulan, dan aksi cepat Edit / Buat Poster.
class HealthHistoryScreen extends ConsumerStatefulWidget {
  final StudentModel? student;

  const HealthHistoryScreen({super.key, this.student});

  @override
  ConsumerState<HealthHistoryScreen> createState() => _HealthHistoryScreenState();
}

class _HealthHistoryScreenState extends ConsumerState<HealthHistoryScreen> {
  StudentModel? _selectedStudent;

  @override
  void initState() {
    super.initState();
    _selectedStudent = widget.student;
  }

  Widget _buildComparisonBadge({
    required double current,
    required double? previous,
    required String unit,
    required Color textColor,
  }) {
    if (previous == null) {
      return Text(
        '$current $unit',
        style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
      );
    }

    final diff = current - previous;
    final isIncrease = diff > 0.05;
    final isDecrease = diff < -0.05;

    Color color = AppColors.darkTextSecondary;
    IconData icon = Icons.remove;
    String diffText = 'Tetap';

    if (isIncrease) {
      color = AppColors.primaryBlue;
      icon = Icons.arrow_upward_rounded;
      diffText = '+${diff.toStringAsFixed(1)} $unit';
    } else if (isDecrease) {
      color = AppColors.statusWatch;
      icon = Icons.arrow_downward_rounded;
      diffText = '${diff.toStringAsFixed(1)} $unit';
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$current $unit',
          style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11, color: color),
              const SizedBox(width: 2),
              Text(
                diffText,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsStreamProvider);
    final scheme = Theme.of(context).colorScheme;
    final gradients = context.gradients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Kesehatan', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          // Selector Siswi (sesuai gaya kartu matte + pill dropdown di gambar referensi)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: studentsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (err, _) => Text('Error: $err'),
              data: (students) {
                if (students.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada data siswi untuk melihat riwayat.'),
                    ),
                  );
                }

                _selectedStudent ??= students.first;
                final activeStudent = students.any((s) => s.id == _selectedStudent?.id)
                    ? students.firstWhere((s) => s.id == _selectedStudent?.id)
                    : students.first;

                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: gradients.matteCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                            'Pilih Siswi',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: scheme.onSurface,
                            ),
                          ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<StudentModel>(
                        initialValue: activeStudent,
                        isExpanded: true,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                        items: students.map((s) {
                          return DropdownMenuItem<StudentModel>(
                            value: s,
                            child: Row(
                              children: [
                                StudentAvatar(
                                  studentId: s.id,
                                  photoUrl: s.photoUrl,
                                  name: s.name,
                                  radius: 14,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${s.name} (${s.grade} - ${s.room})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedStudent = val),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          if (_selectedStudent != null)
            Expanded(
              child: Consumer(
                builder: (context, ref, _) {
                  final examsAsync = ref.watch(studentExaminationsProvider(_selectedStudent!.id));

                  return examsAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Gagal memuat riwayat: $err')),
                    data: (exams) {
                      if (exams.isEmpty) {
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                          child: EmptyStateCard(
                            icon: Icons.access_time_rounded,
                            title: 'Belum Ada Catatan',
                            subtitle: 'Belum ada riwayat pemeriksaan untuk ${_selectedStudent!.name}.',
                            actionLabel: 'Input Pemeriksaan Pertama',
                            onAction: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ExaminationFormScreen(initialStudent: _selectedStudent),
                                ),
                              );
                            },
                          ),
                        );
                      }

                      final chartData = List<ExaminationModel>.from(exams.reversed);

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        children: [
                          HealthTrendChart(examinations: chartData),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Daftar Pemeriksaan (${exams.length} Periode)',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: scheme.onSurface,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ExaminationFormScreen(initialStudent: _selectedStudent),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Input Baru'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          ...List.generate(exams.length, (index) {
                            final current = exams[index];
                            final previous = (index + 1 < exams.length) ? exams[index + 1] : null;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: gradients.matteCard,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: scheme.outlineVariant),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryBlue.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          current.periodString,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryBlue,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        DateFormat('d MMM yyyy', 'id').format(current.examinationDate),
                                        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                  Divider(height: 22, color: scheme.outlineVariant),
                                  // Grid 2x3 yang lega dan anti-overflow
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricBox(
                                          label: 'Berat Badan',
                                          child: _buildComparisonBadge(
                                            current: current.weight,
                                            previous: previous?.weight,
                                            unit: 'kg',
                                            textColor: scheme.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _MetricBox(
                                          label: 'Tinggi Badan',
                                          child: _buildComparisonBadge(
                                            current: current.height,
                                            previous: previous?.height,
                                            unit: 'cm',
                                            textColor: scheme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricBox(
                                          label: 'Tekanan Darah',
                                          child: Text(
                                            '${current.systolic}/${current.diastolic} mmHg',
                                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: scheme.onSurface),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _MetricBox(
                                          label: 'Saturasi SpO2',
                                          child: Text(
                                            '${current.spo2}%',
                                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: scheme.onSurface),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricBox(
                                          label: 'Suhu Tubuh',
                                          child: Text(
                                            '${current.temperature}°C',
                                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: scheme.onSurface),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _MetricBox(
                                          label: 'Denyut Nadi',
                                          child: Text(
                                            '${current.pulse} bpm',
                                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: scheme.onSurface),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (current.notes.isNotEmpty) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'Catatan: ${current.notes}',
                                        style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant, fontStyle: FontStyle.italic),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 14),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => ExaminationFormScreen(
                                                initialStudent: _selectedStudent,
                                                existingExamination: current,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.edit_rounded, size: 16),
                                        label: const Text('Edit'),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => PosterGeneratorScreen(
                                                initialStudent: _selectedStudent,
                                                initialExamination: current,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                                        label: const Text('Buat Poster'),
                                        style: FilledButton.styleFrom(backgroundColor: AppColors.primaryBlue),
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
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final Widget child;

  const _MetricBox({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: child,
          ),
        ],
      ),
    );
  }
}
