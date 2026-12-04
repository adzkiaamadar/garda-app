import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../widgets/student_avatar.dart';

class StudentFormScreen extends ConsumerStatefulWidget {
  final StudentModel? student;

  const StudentFormScreen({super.key, this.student});

  @override
  ConsumerState<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends ConsumerState<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _nisController;
  late TextEditingController _gradeController;
  late TextEditingController _roomController;

  Uint8List? _selectedImageBytes;
  String? _currentPhotoUrl;
  bool _isLoading = false;

  bool get isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.student?.name ?? '');
    _nisController = TextEditingController(text: widget.student?.nis ?? '');
    _gradeController = TextEditingController(text: widget.student?.grade ?? '');
    _roomController = TextEditingController(text: widget.student?.room ?? '');
    _currentPhotoUrl = widget.student?.photoUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nisController.dispose();
    _gradeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _selectedImageBytes = bytes;
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        final isDenied = e.code.contains('denied');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isDenied
                  ? 'Izin ${source == ImageSource.camera ? "kamera" : "galeri"} ditolak. Aktifkan izin di Pengaturan HP.'
                  : 'Gagal mengakses ${source == ImageSource.camera ? "kamera" : "galeri"}: ${e.message}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih foto: $e')),
        );
      }
    }
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.blue),
              title: const Text('Ambil Foto Kamera'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.green),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final firestoreService = ref.read(firestoreServiceProvider);

      String? photoUrl = _currentPhotoUrl;

      if (isEditing) {
        final studentId = widget.student!.id;
        if (_selectedImageBytes != null) {
          await firestoreService.saveStudentPhoto(studentId, _selectedImageBytes!);
          photoUrl = 'blob';
          ref.invalidate(studentPhotoProvider(studentId));
        }

        final studentData = StudentModel(
          id: studentId,
          name: _nameController.text.trim(),
          nis: _nisController.text.trim(),
          grade: _gradeController.text.trim(),
          room: _roomController.text.trim(),
          photoUrl: photoUrl,
          createdAt: widget.student!.createdAt,
          updatedAt: DateTime.now(),
        );
        await firestoreService.updateStudent(studentData);
      } else {
        if (_selectedImageBytes != null) {
          photoUrl = 'blob';
        }
        final studentData = StudentModel(
          id: '',
          name: _nameController.text.trim(),
          nis: _nisController.text.trim(),
          grade: _gradeController.text.trim(),
          room: _roomController.text.trim(),
          photoUrl: photoUrl,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        final newId = await firestoreService.addStudent(studentData);
        if (_selectedImageBytes != null) {
          await firestoreService.saveStudentPhoto(newId, _selectedImageBytes!);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'Data siswi berhasil diperbarui' : 'Siswi baru berhasil ditambahkan',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Data Siswi' : 'Tambah Siswi Baru'),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Menyimpan data siswi...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Foto Siswi Picker
                    Center(
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: _showImagePickerModal,
                            child: _selectedImageBytes != null
                                ? CircleAvatar(
                                    radius: 54,
                                    backgroundImage: MemoryImage(_selectedImageBytes!),
                                  )
                                : StudentAvatar(
                                    studentId: widget.student?.id,
                                    photoUrl: _currentPhotoUrl,
                                    name: _nameController.text.isNotEmpty
                                        ? _nameController.text
                                        : 'Siswi',
                                    radius: 54,
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Material(
                              elevation: 2,
                              shape: const CircleBorder(),
                              color: Theme.of(context).colorScheme.primary,
                              child: InkWell(
                                onTap: _showImagePickerModal,
                                customBorder: const CircleBorder(),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: _showImagePickerModal,
                        icon: const Icon(Icons.upload, size: 18),
                        label: Text(
                          _selectedImageBytes != null || _currentPhotoUrl != null
                              ? 'Ubah Foto'
                              : 'Upload Foto',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Input Nama
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap Siswi *',
                        hintText: 'Contoh: Aisyah Nurul Hikmah',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama siswi wajib diisi';
                        }
                        return null;
                      },
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),

                    // Input NIS
                    TextFormField(
                      controller: _nisController,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Induk Siswa (NIS) *',
                        hintText: 'Contoh: 202409101',
                        prefixIcon: Icon(Icons.badge_outlined),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'NIS wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Input Kelas
                    TextFormField(
                      controller: _gradeController,
                      decoration: const InputDecoration(
                        labelText: 'Kelas *',
                        hintText: 'Contoh: X IPA 1, VII B, dsb.',
                        prefixIcon: Icon(Icons.school_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Kelas wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Input Kamar
                    TextFormField(
                      controller: _roomController,
                      decoration: const InputDecoration(
                        labelText: 'Kamar Asrama *',
                        hintText: 'Contoh: Khadijah 03, Maryam 1',
                        prefixIcon: Icon(Icons.meeting_room_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Kamar asrama wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),

                    // Tombol Simpan
                    FilledButton.icon(
                      onPressed: _saveStudent,
                      icon: const Icon(Icons.save),
                      label: Text(
                        isEditing ? 'Simpan Perubahan' : 'Tambah Siswi',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
