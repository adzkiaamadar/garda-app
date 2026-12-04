import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klock_app/widgets/poster_template.dart';
import 'package:printing/printing.dart';
import '../../models/student_model.dart';
import '../../models/examination_model.dart';
import '../../providers/student_provider.dart';
import '../../providers/export_provider.dart';
import '../../widgets/empty_state_card.dart';
import '../../widgets/student_avatar.dart';
import '../examinations/examination_form_screen.dart';

class PosterGeneratorScreen extends ConsumerStatefulWidget {
  final StudentModel? initialStudent;
  final ExaminationModel? initialExamination;

  const PosterGeneratorScreen({
    super.key,
    this.initialStudent,
    this.initialExamination,
  });

  @override
  ConsumerState<PosterGeneratorScreen> createState() => _PosterGeneratorScreenState();
}

class _PosterGeneratorScreenState extends ConsumerState<PosterGeneratorScreen> {
  final GlobalKey _posterKey = GlobalKey();

  StudentModel? _selectedStudent;
  late int _selectedMonth;
  late int _selectedYear;

  ExaminationModel? _currentExamination;
  bool _isLoadingExam = false;
  bool _isProcessingExport = false;
  String _processingMessage = '';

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
    _selectedStudent = widget.initialStudent;
    _currentExamination = widget.initialExamination;
    _selectedMonth = widget.initialExamination?.month ?? now.month;
    _selectedYear = widget.initialExamination?.year ?? now.year;

    if (_currentExamination == null && _selectedStudent != null) {
      _loadExamination();
    }
  }

  Future<void> _loadExamination() async {
    if (_selectedStudent == null) return;
    setState(() => _isLoadingExam = true);
    try {
      final exam = await ref.read(firestoreServiceProvider).getExamination(
            _selectedStudent!.id,
            _selectedYear,
            _selectedMonth,
          );
      if (mounted) {
        setState(() {
          _currentExamination = exam;
        });
      }
    } catch (e) {
      debugPrint('Error loading exam: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoadingExam = false);
      }
    }
  }

  Future<void> _savePng() async {
    if (_selectedStudent == null || _currentExamination == null) return;
    setState(() {
      _isProcessingExport = true;
      _processingMessage = 'Membuat gambar resolusi 1080x1350...';
    });

    try {
      final exportService = ref.read(exportServiceProvider);
      final pngBytes = await exportService.capturePng(_posterKey);

      final cleanName = _selectedStudent!.name.replaceAll(RegExp(r'[^\w\s]+'), '').replaceAll(' ', '_');
      final fileName = 'Poster_Kesehatan_${cleanName}_${_selectedMonth}_$_selectedYear';
      final savedPath = await exportService.savePngToDownloads(pngBytes: pngBytes, fileName: fileName);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Poster berhasil disimpan ke Download: $savedPath'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan PNG: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingExport = false);
      }
    }
  }

  Future<void> _exportPdf() async {
    if (_selectedStudent == null || _currentExamination == null) return;
    setState(() {
      _isProcessingExport = true;
      _processingMessage = 'Membuat dokumen PDF...';
    });

    try {
      final exportService = ref.read(exportServiceProvider);
      final pngBytes = await exportService.capturePng(_posterKey);

      final cleanName = _selectedStudent!.name.replaceAll(RegExp(r'[^\w\s]+'), '').replaceAll(' ', '_');
      final fileName = 'Laporan_Kesehatan_${cleanName}_${_selectedMonth}_$_selectedYear';
      final pdfFile = await exportService.generatePdf(pngBytes: pngBytes, fileName: fileName);

      if (mounted) {
        // Tampilkan opsi print / share langsung PDF
        await Printing.layoutPdf(
          onLayout: (format) async => await pdfFile.readAsBytes(),
          name: fileName,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal export PDF: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingExport = false);
      }
    }
  }

  Future<void> _shareWhatsApp() async {
    if (_selectedStudent == null || _currentExamination == null) return;
    setState(() {
      _isProcessingExport = true;
      _processingMessage = 'Menyiapkan poster untuk WhatsApp...';
    });

    try {
      final exportService = ref.read(exportServiceProvider);
      final pngBytes = await exportService.capturePng(_posterKey);

      final cleanName = _selectedStudent!.name.replaceAll(RegExp(r'[^\w\s]+'), '').replaceAll(' ', '_');
      final fileName = 'Poster_Kesehatan_${cleanName}_${_selectedMonth}_$_selectedYear';
      final file = await exportService.savePngFile(pngBytes: pngBytes, fileName: fileName);

      final caption =
          'Laporan Kesehatan Santri: ${_selectedStudent!.name} (Kelas ${_selectedStudent!.grade})\n'
          'Periode: ${_monthNames[_selectedMonth - 1]} $_selectedYear\n'
          'BB: ${_currentExamination!.weight} kg | TB: ${_currentExamination!.height} cm | TD: ${_currentExamination!.bloodPressure} mmHg\n'
          'SpO2: ${_currentExamination!.spo2}% | Suhu: ${_currentExamination!.temperature}°C | Nadi: ${_currentExamination!.pulse} bpm\n'
          'Unit Kesehatan Asrama - Garda App';

      await exportService.shareFile(
        file: file,
        text: caption,
        mimeType: 'image/png',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membagikan ke WhatsApp: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessingExport = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Poster Otomatis', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Kontrol Pemilihan Siswi & Periode
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pilih Siswi & Periode Pemeriksaan',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        // Dropdown Siswi
                        studentsAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (e, _) => Text('Error: $e'),
                          data: (students) {
                            if (students.isEmpty) {
                              return const Text('Belum ada data siswi.');
                            }

                            final currentSelected = _selectedStudent != null
                                ? students.firstWhere(
                                    (s) => s.id == _selectedStudent!.id,
                                    orElse: () => students.first,
                                  )
                                : null;

                            return DropdownButtonFormField<StudentModel>(
                              value: currentSelected,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Siswi',
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              items: students.map((s) {
                                return DropdownMenuItem<StudentModel>(
                                  value: s,
                                  child: Row(
                                    children: [
                                      StudentAvatar(studentId: s.id, photoUrl: s.photoUrl, name: s.name, radius: 12),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text('${s.name} (${s.grade})', overflow: TextOverflow.ellipsis)),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() => _selectedStudent = val);
                                _loadExamination();
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        // Pemilih Bulan & Tahun
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: DropdownButtonFormField<int>(
                                value: _selectedMonth,
                                decoration: const InputDecoration(
                                  labelText: 'Bulan',
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: List.generate(12, (index) {
                                  return DropdownMenuItem<int>(
                                    value: index + 1,
                                    child: Text(_monthNames[index]),
                                  );
                                }),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedMonth = val);
                                    _loadExamination();
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<int>(
                                value: _selectedYear,
                                decoration: const InputDecoration(
                                  labelText: 'Tahun',
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: [
                                  DateTime.now().year - 1,
                                  DateTime.now().year,
                                  DateTime.now().year + 1,
                                ].map((y) => DropdownMenuItem<int>(value: y, child: Text('$y'))).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedYear = val);
                                    _loadExamination();
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Area Preview Poster
                if (_isLoadingExam)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Mengambil data kesehatan siswi...'),
                        ],
                      ),
                    ),
                  )
                else if (_selectedStudent == null)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('Pilih siswi terlebih dahulu untuk membuat poster.')),
                    ),
                  )
                else if (_currentExamination == null)
                  EmptyStateCard(
                    icon: Icons.assignment_late_outlined,
                    title: 'Belum Ada Pemeriksaan',
                    subtitle:
                        'Belum ada pemeriksaan untuk ${_selectedStudent!.name} pada periode ${_monthNames[_selectedMonth - 1]} $_selectedYear.',
                    actionLabel: 'Input Pemeriksaan Periode Ini',
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ExaminationFormScreen(initialStudent: _selectedStudent),
                        ),
                      ).then((_) => _loadExamination());
                    },
                  )
                else ...[
                  // Poster Template interaktif di dalam RepaintBoundary
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: RepaintBoundary(
                        key: _posterKey,
                        child: PosterTemplate(
                          student: _selectedStudent!,
                          examination: _currentExamination!,
                          photoBytes: ref.watch(studentPhotoProvider(_selectedStudent!.id)).asData?.value,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tombol Aksi (Simpan PNG, PDF, Share WA)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isProcessingExport ? null : _savePng,
                          icon: const Icon(Icons.image),
                          label: const Text('Simpan PNG'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isProcessingExport ? null : _exportPdf,
                          icon: const Icon(Icons.picture_as_pdf),
                          label: const Text('Export PDF'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: _isProcessingExport ? null : _shareWhatsApp,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text(
                      'Bagikan Poster via WhatsApp',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366), // Warna hijau WhatsApp
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),

          // Loading overlay saat memproses export / render
          if (_isProcessingExport)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(_processingMessage, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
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
