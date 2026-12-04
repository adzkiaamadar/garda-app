# Garda App — Student Health Monitoring

**Garda** adalah aplikasi monitoring kesehatan yang dirancang untuk membantu pengelolaan dan pemantauan data kesehatan siswi secara digital.

Aplikasi ini dikembangkan menggunakan **Flutter, Dart, Firebase, dan Riverpod** dengan fokus pada pencatatan pemeriksaan, pemantauan kondisi kesehatan, serta penyajian informasi dalam bentuk yang mudah dipahami.

## Fitur Utama

- **Dashboard** — Menampilkan ringkasan informasi kesehatan.
- **Manajemen Siswi** — Mengelola data siswi.
- **Pemeriksaan Kesehatan** — Mencatat hasil pemeriksaan kesehatan.
- **Monitoring** — Memantau perkembangan dan riwayat kesehatan.
- **Poster Kesehatan** — Menghasilkan poster informasi kesehatan berdasarkan data pemeriksaan.

*Catatan: Sesuaikan daftar fitur dengan implementasi aktual aplikasi.*

## Teknologi

- Flutter & Dart
- Firebase
- Cloud Firestore
- Riverpod
- Android SDK

## Persiapan dan Instalasi

Pastikan perangkat pengembangan sudah memiliki Flutter SDK, Dart SDK, Android SDK, serta VS Code atau Android Studio.

### 1. Clone Repository

```bash
git clone https://github.com/adzkiaamadar/garda-app.git
```

### 2. Masuk ke Folder Project

```bash
cd garda-app
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Konfigurasi Firebase

Hubungkan project dengan Firebase sesuai konfigurasi aplikasi.

Pastikan file konfigurasi Android tersedia di:

```text
android/app/google-services.json
```

Jangan mengunggah file konfigurasi atau kredensial sensitif ke repository publik jika tidak diperlukan.

### 5. Jalankan Aplikasi

```bash
flutter run
```

## Struktur Project

Struktur berikut merupakan gambaran pengelompokan kode aplikasi:

```text
lib/
├── core/
│   ├── theme.dart
│   └── ...
├── features/
│   ├── dashboard/
│   ├── students/
│   ├── health_check/
│   ├── monitoring/
│   └── ...
├── main.dart
└── ...
```

## Pengembangan

Sebelum melakukan perubahan kode, pastikan:

1. Meng