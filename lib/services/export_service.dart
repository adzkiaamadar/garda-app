import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:file_saver/file_saver.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

class ExportService {
  /// Capture RepaintBoundary menjadi bytes PNG dengan resolusi 1080 x 1350
  Future<Uint8List> capturePng(GlobalKey repaintKey) async {
    final boundary = repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw Exception('RenderRepaintBoundary tidak ditemukan');
    }

    // Resolusi dasar 540x675 dikalikan 2.0 = 1080 x 1350 (Portrait 4:5)
    final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw Exception('Gagal mengonversi gambar ke PNG');
    }

    return byteData.buffer.asUint8List();
  }

  /// Simpan bytes PNG ke penyimpanan publik Android (folder Download via MediaStore / FileSaver)
  /// agar dapat dibuka melalui File Manager dan tidak hilang saat cache dibersihkan.
  Future<String> savePngToDownloads({
    required Uint8List pngBytes,
    required String fileName,
  }) async {
    final savedPath = await FileSaver.instance.saveToDownloads(
      name: fileName,
      bytes: pngBytes,
      fileExtension: 'png',
      mimeType: MimeType.png,
      subfolder: 'Garda',
    );

    if (savedPath == null) {
      throw Exception('Gagal menyimpan file PNG');
    }

    return savedPath;
  }

  /// Simpan bytes PNG ke temporary/cache file (digunakan untuk Share ke WhatsApp / PDF)
  Future<File> savePngFile({
    required Uint8List pngBytes,
    required String fileName,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName.png');
    await file.writeAsBytes(pngBytes, flush: true);
    return file;
  }

  /// Buat dokumen PDF dari poster gambar dan kembalikan File PDF
  Future<File> generatePdf({
    required Uint8List pngBytes,
    required String fileName,
  }) async {
    final pdf = pw.Document();
    final pdfImage = pw.MemoryImage(pngBytes);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Image(pdfImage, fit: pw.BoxFit.contain),
          );
        },
      ),
    );

    final tempDir = await getTemporaryDirectory();
    final pdfFile = File('${tempDir.path}/$fileName.pdf');
    await pdfFile.writeAsBytes(await pdf.save(), flush: true);
    return pdfFile;
  }

  /// Share PNG / PDF ke WhatsApp atau aplikasi lain
  Future<void> shareFile({
    required File file,
    required String text,
    String? mimeType,
  }) async {
    final xFile = XFile(file.path, mimeType: mimeType);
    await Share.shareXFiles(
      [xFile],
      text: text,
      subject: 'Laporan Kesehatan Siswi Asrama',
    );
  }
}
