# TODO Garda App

Monitoring Kesehatan Siswi Asrama

## 1. Setup & Konfigurasi
- [x] Analisis starter project & perencanaan
- [x] Penambahan dependensi (`firebase_storage`, `image_picker`, `pdf`, `printing`, `share_plus`, `path_provider`)
- [x] Inisialisasi Firebase & konfigurasi proyek

## 2. Fitur 1: Data Siswi (Prioritas 1)
- [x] Model `StudentModel`
- [x] Service `FirestoreService` (CRUD Siswi) & `StorageService` (Upload Foto Siswi)
- [x] Provider `StudentProvider` (Notifier & StreamProvider)
- [x] Screen Daftar Siswi (`StudentListScreen`) dengan pencarian (Nama, NIS, Kelas, Kamar)
- [x] Screen Form Tambah & Edit Siswi (`StudentFormScreen`) + Upload Foto Siswi
- [x] Fitur Hapus Siswi dengan dialog konfirmasi

## 3. Fitur 2: Pemeriksaan Kesehatan (Prioritas 2)
- [x] Model `ExaminationModel` (BB, TB, TD, SpO2, Suhu, Nadi, Catatan, Periode Bulan & Tahun)
- [x] Service & Provider Pemeriksaan Kesehatan
- [x] Screen Form Pemeriksaan (`ExaminationFormScreen`) dengan pemilih siswi & periode
- [x] Validasi satu pemeriksaan utama per siswi per bulan (riwayat lama tetap tersimpan)

## 4. Fitur 3: Riwayat Kesehatan (Prioritas 3)
- [x] Screen Riwayat Kesehatan Siswi (`HealthHistoryScreen`)
- [x] Komparasi data antarbulan (indikator perubahan)
- [x] Grafik sederhana tren kesehatan (BB, TD, Suhu, Nadi) via `HealthTrendChart`
- [x] Filter berdasarkan periode pemeriksaan

## 5. Fitur 4: Poster Generator (Prioritas 4 - Fitur Utama)
- [x] Dynamic Widget Template Poster 4:5 (1080 x 1350) dengan palet Biru, Putih, Hijau
- [x] Screen Poster Generator (`PosterGeneratorScreen`) dengan pilihan siswi & periode
- [x] Fitur Preview Poster interaktif (zoomable/responsive)
- [x] Fitur Simpan PNG ke galeri/storage via RepaintBoundary (1080 x 1350)
- [x] Fitur Export PDF via `Printing`
- [x] Fitur Share melalui WhatsApp via `share_plus`

## 6. Fitur 5: Dashboard & Penyempurnaan UI (Prioritas 5)
- [x] Screen Dashboard (`DashboardScreen`) dengan:
  - Jumlah total siswi
  - Jumlah pemeriksaan bulan ini
  - Jumlah siswi yang belum diperiksa bulan ini
  - Tombol akses cepat (Pemeriksaan, Siswi, Riwayat, Poster)
  - Daftar santriwati yang perlu diperiksa bulan berjalan
- [x] Integrasi Navigation Shell (`MainShell` dengan Bottom Navigation Bar)
- [x] Jalankan `flutter analyze` dan perbaiki semua error (Status: No issues found!)
