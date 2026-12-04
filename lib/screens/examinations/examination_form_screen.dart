import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../models/student_model.dart';
import '../../models/examination_model.dart';
import '../../providers/student_provider.dart';
import '../../widgets/student_avatar.dart';

/// Halaman Input Pemeriksaan Kesehatan Bulanan dengan desain Vital Stepper Pill
/// (Berat Badan, Tinggi Badan, Tekanan Darah, SpO2, Suhu Tubuh, Denyut Nadi).
class ExaminationFormScreen extends ConsumerStatefulWidget {
  final StudentModel? initialStudent;
  final ExaminationModel? existingExamination;

  const ExaminationFormScreen({
    super.key,
    this.initialStudent,
    this.existingExamination,
  });

  @override
  ConsumerState<ExaminationFormScreen> createState() => _ExaminationFormScreenState();
}

class _ExaminationFormScreenState extends ConsumerState<ExaminationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  StudentModel? _selectedStudent;
  late int _selectedMonth;
  late int _selectedYear;
  late DateTime _examinationDate;

  double? _weight;
  double? _height;
  int? _spo2;
  double? _temperature;
  int? _pulse;

  late TextEditingController _bpController;
  late TextEditingController _notesController;

  bool _isLoading = false;
  bool _isCheckingExisting = false;
  bool _hasExistingRecordForPeriod = false;

  final List<String> _monthNames = const [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final existing = widget.existingExamination;

    _selectedStudent = widget.initialStudent;
    _selectedMonth = existing?.month ?? now.month;
    _selectedYear = existing?.year ?? now.year;
    _examinationDate = existing?.examinationDate ?? now;

    _weight = existing?.weight;
    _height = existing?.height;
    _spo2 = existing?.spo2;
    _temperature = existing?.temperature;
    _pulse = existing?.pulse;

    _bpController = TextEditingController(
      text: existing != null ? '${existing.systolic}/${existing.diastolic}' : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    if (_selectedStudent != null && existing == null) {
      _checkExistingRecord();
    }
  }

  @override
  void dispose() {
    _bpController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingRecord() async {
    if (_selectedStudent == null) return;
    setState(() => _isCheckingExisting = true);
    try {
      final existing = await ref.read(firestoreServiceProvider).getExamination(
            _selectedStudent!.id,
            _selectedYear,
            _selectedMonth,
          );
      if (mounted) {
        setState(() {
          _hasExistingRecordForPeriod = existing != null;
        });
      }
    } catch (_) {
      // Ignored
    } finally {
      if (mounted) {
        setState(() => _isCheckingExisting = false);
      }
    }
  }

  Future<void> _saveExamination() async {
    if (_selectedStudent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih siswi terlebih dahulu'),
          backgroundColor: AppColors.statusWatch,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_weight == null || _height == null || _spo2 == null || _temperature == null || _pulse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lengkapi seluruh data pemeriksaan (Berat, Tinggi, SpO2, Suhu, dan Nadi).'),
          backgroundColor: AppColors.statusWatch,
        ),
      );
      return;
    }

    // Parse Tekanan Darah (format "111/72")
    final bpParts = _bpController.text.trim().split('/');
    final systolic = int.tryParse(bpParts.isNotEmpty ? bpParts[0].trim() : '') ?? 120;
    final diastolic = int.tryParse(bpParts.length > 1 ? bpParts[1].trim() : '') ?? 80;

    setState(() => _isLoading = true);

    try {
      final docId = ExaminationModel.makeDocId(_selectedStudent!.id, _selectedYear, _selectedMonth);

      final exam = ExaminationModel(
        id: docId,
        studentId: _selectedStudent!.id,
        studentName: _selectedStudent!.name,
        studentNis: _selectedStudent!.nis,
        studentGrade: _selectedStudent!.grade,
        studentRoom: _selectedStudent!.room,
        studentPhotoUrl: _selectedStudent!.photoUrl,
        weight: double.parse(_weight!.toStringAsFixed(1)),
        height: double.parse(_height!.toStringAsFixed(1)),
        systolic: systolic,
        diastolic: diastolic,
        spo2: _spo2!,
        temperature: double.parse(_temperature!.toStringAsFixed(1)),
        pulse: _pulse!,
        notes: _notesController.text.trim(),
        month: _selectedMonth,
        year: _selectedYear,
        examinationDate: _examinationDate,
        createdAt: DateTime.now(),
      );

      await ref.read(firestoreServiceProvider).saveExamination(exam);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _hasExistingRecordForPeriod
                  ? 'Data pemeriksaan ${_selectedStudent!.name} periode ${_monthNames[_selectedMonth - 1]} $_selectedYear berhasil diperbarui'
                  : 'Pemeriksaan kesehatan ${_selectedStudent!.name} berhasil disimpan',
            ),
            backgroundColor: AppColors.statusIdeal,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pemeriksaan: $e'),
            backgroundColor: AppColors.statusUnchecked,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Dialog untuk edit angka manual saat nilai di tengah pill diketuk
  Future<void> _editNumericValue({
    required String title,
    required String initialValue,
    required bool isDecimal,
    required ValueChanged<double> onSaved,
  }) async {
    String currentText = initialValue;
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initialValue,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
          decoration: const InputDecoration(hintText: 'Masukkan angka...'),
          onChanged: (val) => currentText = val,
          onFieldSubmitted: (val) => Navigator.of(ctx).pop(val),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(currentText),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null) {
      final parsed = double.tryParse(result.trim().replaceAll(',', '.'));
      if (parsed != null && parsed > 0) {
        onSaved(parsed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsStreamProvider);
    final scheme = Theme.of(context).colorScheme;
    final gradients = context.gradients;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Bulanan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Menyimpan data pemeriksaan...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Pilih Siswi & Periode dalam 1 Card rapi
                    Container(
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
                            'Siswi & Periode',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 22),
                          studentsAsync.when(
                            loading: () => const LinearProgressIndicator(),
                            error: (e, _) => Text('Error: $e', style: const TextStyle(color: AppColors.statusUnchecked)),
                            data: (students) {
                              if (students.isEmpty) {
                                return const Text(
                                  'Belum ada data siswi. Tambahkan siswi terlebih dahulu di menu Siswi.',
                                  style: TextStyle(color: AppColors.statusWatch),
                                );
                              }

                              final currentSelected = _selectedStudent != null
                                  ? students.firstWhere(
                                      (s) => s.id == _selectedStudent!.id,
                                      orElse: () => students.first,
                                    )
                                  : null;

                              return DropdownButtonFormField<StudentModel>(
                                initialValue: currentSelected,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Pilih Siswi *',
                                ),
                                hint: const Text('Pilih nama siswi...'),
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
                                onChanged: (selected) {
                                  setState(() => _selectedStudent = selected);
                                  _checkExistingRecord();
                                },
                                validator: (val) => val == null ? 'Pilih salah satu siswi' : null,
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: DropdownButtonFormField<int>(
                                  initialValue: _selectedMonth,
                                  decoration: const InputDecoration(labelText: 'Bulan'),
                                  items: List.generate(12, (index) {
                                    return DropdownMenuItem<int>(
                                      value: index + 1,
                                      child: Text(_monthNames[index]),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedMonth = val);
                                      _checkExistingRecord();
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 2,
                                child: DropdownButtonFormField<int>(
                                  initialValue: _selectedYear,
                                  decoration: const InputDecoration(labelText: 'Tahun'),
                                  items: [
                                    DateTime.now().year - 1,
                                    DateTime.now().year,
                                    DateTime.now().year + 1,
                                  ].map((year) => DropdownMenuItem<int>(value: year, child: Text('$year'))).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedYear = val);
                                      _checkExistingRecord();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          if (_isCheckingExisting) ...[
                            const SizedBox(height: 10),
                            const LinearProgressIndicator(),
                          ],
                          if (_hasExistingRecordForPeriod) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.statusWatch.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline_rounded, color: AppColors.statusWatch, size: 18),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Data periode ini sudah ada. Menyimpan akan memperbarui data bulan ini.',
                                      style: TextStyle(fontSize: 12, color: AppColors.statusWatch),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Card Vital Stepper Pill (Sesuai Gambar Referensi)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: gradients.matteCard,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          // Baris 1: Berat Badan & Tinggi Badan
                          Row(
                            children: [
                              Expanded(
                                child: _VitalStepperPill(
                                  label: 'Berat Badan (kg)',
                                  valueText: _weight != null ? _weight!.toStringAsFixed(1).replaceAll('.', ',') : '-',
                                  onDecrement: () => setState(() => _weight = ((_weight ?? 45.0) - 0.5).clamp(15.0, 200.0)),
                                  onIncrement: () => setState(() => _weight = ((_weight ?? 45.0) + 0.5).clamp(15.0, 200.0)),
                                  onTapValue: () => _editNumericValue(
                                    title: 'Berat Badan (kg)',
                                    initialValue: _weight?.toStringAsFixed(1) ?? '',
                                    isDecimal: true,
                                    onSaved: (v) => setState(() => _weight = v.clamp(15.0, 200.0)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _VitalStepperPill(
                                  label: 'Tinggi Badan (cm)',
                                  valueText: _height != null ? _height!.toStringAsFixed(0) : '-',
                                  onDecrement: () => setState(() => _height = ((_height ?? 155.0) - 1).clamp(80.0, 220.0)),
                                  onIncrement: () => setState(() => _height = ((_height ?? 155.0) + 1).clamp(80.0, 220.0)),
                                  onTapValue: () => _editNumericValue(
                                    title: 'Tinggi Badan (cm)',
                                    initialValue: _height?.toStringAsFixed(0) ?? '',
                                    isDecimal: false,
                                    onSaved: (v) => setState(() => _height = v.clamp(80.0, 220.0)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Baris 2: Tekanan Darah & Saturasi SpO2
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tekanan Darah',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      height: 48,
                                      padding: const EdgeInsets.symmetric(horizontal: 14),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).inputDecorationTheme.fillColor,
                                        borderRadius: BorderRadius.circular(24),
                                        border: Border.all(color: scheme.outlineVariant),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextFormField(
                                              controller: _bpController,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: scheme.onSurface,
                                              ),
                                              decoration: const InputDecoration(
                                                hintText: '120/80',
                                                border: InputBorder.none,
                                                enabledBorder: InputBorder.none,
                                                focusedBorder: InputBorder.none,
                                                filled: false,
                                                contentPadding: EdgeInsets.zero,
                                                isDense: true,
                                              ),
                                              validator: (v) {
                                                if (v == null || !v.contains('/')) return 'Format 120/80';
                                                return null;
                                              },
                                            ),
                                          ),
                                          Text(
                                            'mmHg',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: scheme.onSurfaceVariant,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _VitalStepperPill(
                                  label: 'Saturasi SpO2',
                                  valueText: _spo2 != null ? '$_spo2' : '-',
                                  unit: '%',
                                  onDecrement: () => setState(() => _spo2 = ((_spo2 ?? 98) - 1).clamp(70, 100)),
                                  onIncrement: () => setState(() => _spo2 = ((_spo2 ?? 98) + 1).clamp(70, 100)),
                                  onTapValue: () => _editNumericValue(
                                    title: 'Saturasi SpO2 (%)',
                                    initialValue: _spo2?.toString() ?? '',
                                    isDecimal: false,
                                    onSaved: (v) => setState(() => _spo2 = v.toInt().clamp(70, 100)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Baris 3: Suhu Tubuh & Denyut Nadi
                          Row(
                            children: [
                              Expanded(
                                child: _VitalStepperPill(
                                  label: 'Suhu Tubuh',
                                  valueText: _temperature != null ? _temperature!.toStringAsFixed(1).replaceAll('.', ',') : '-',
                                  unit: '°C',
                                  onDecrement: () =>
                                      setState(() => _temperature = ((_temperature ?? 36.5) - 0.1).clamp(34.0, 42.0)),
                                  onIncrement: () =>
                                      setState(() => _temperature = ((_temperature ?? 36.5) + 0.1).clamp(34.0, 42.0)),
                                  onTapValue: () => _editNumericValue(
                                    title: 'Suhu Tubuh (°C)',
                                    initialValue: _temperature?.toStringAsFixed(1) ?? '',
                                    isDecimal: true,
                                    onSaved: (v) => setState(() => _temperature = v.clamp(34.0, 42.0)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _VitalStepperPill(
                                  label: 'Denyut Nadi',
                                  valueText: _pulse != null ? '$_pulse' : '-',
                                  unit: 'bpm',
                                  onDecrement: () => setState(() => _pulse = ((_pulse ?? 80) - 1).clamp(40, 200)),
                                  onIncrement: () => setState(() => _pulse = ((_pulse ?? 80) + 1).clamp(40, 200)),
                                  onTapValue: () => _editNumericValue(
                                    title: 'Denyut Nadi (bpm)',
                                    initialValue: _pulse?.toString() ?? '',
                                    isDecimal: false,
                                    onSaved: (v) => setState(() => _pulse = v.toInt().clamp(40, 200)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Catatan Kesehatan
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Kesehatan',
                        hintText: 'Kondisi umum sehat, tidak ada keluhan, flu ringan, dsb.',
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. Tombol Simpan Biru Sesuai Tema App
                    Container(
                      decoration: BoxDecoration(
                        gradient: gradients.primaryBlue,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: gradients.primaryGlow,
                      ),
                      child: FilledButton.icon(
                        onPressed: _saveExamination,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text(
                          _hasExistingRecordForPeriod ? 'Perbarui Pemeriksaan' : 'Simpan Pemeriksaan',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Widget pill stepper dengan tombol `-` dan `+` di kiri/kanan serta angka di tengah.
class _VitalStepperPill extends StatelessWidget {
  final String label;
  final String valueText;
  final String? unit;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onTapValue;

  const _VitalStepperPill({
    required this.label,
    required this.valueText,
    this.unit,
    required this.onDecrement,
    required this.onIncrement,
    required this.onTapValue,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fillColor = Theme.of(context).inputDecorationTheme.fillColor ?? scheme.surface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepperCircleBtn(icon: Icons.remove_rounded, onTap: onDecrement),
              Expanded(
                child: GestureDetector(
                  onTap: onTapValue,
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: RichText(
                        text: TextSpan(
                          text: valueText,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurface,
                          ),
                          children: [
                            if (unit != null)
                              TextSpan(
                                text: ' $unit',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _StepperCircleBtn(icon: Icons.add_rounded, onTap: onIncrement),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepperCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _StepperCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 17, color: scheme.onSurface),
        ),
      ),
    );
  }
}
