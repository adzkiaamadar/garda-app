import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/student_provider.dart';

/// Avatar siswi yang mendukung:
/// 1. Foto Firestore Blob (`photoUrl == 'blob'` dengan `studentId`)
/// 2. Data URI Base64
/// 3. URL gambar jaringan
/// 4. Fallback inisial nama jika belum ada foto
class StudentAvatar extends ConsumerWidget {
  final String? studentId;
  final String? photoUrl;
  final String name;
  final double radius;

  const StudentAvatar({
    super.key,
    this.studentId,
    required this.photoUrl,
    required this.name,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : '?';

    final theme = Theme.of(context);

    Widget buildFallback() => CircleAvatar(
          radius: radius,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            initials,
            style: TextStyle(
              fontSize: radius * 0.75,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        );

    if (photoUrl == null || photoUrl!.trim().isEmpty) {
      return buildFallback();
    }

    // Jika foto disimpan sebagai Firestore Blob
    if (photoUrl == 'blob' && studentId != null && studentId!.isNotEmpty) {
      final photoAsync = ref.watch(studentPhotoProvider(studentId!));
      return photoAsync.when(
        loading: buildFallback,
        error: (_, _) => buildFallback(),
        data: (bytes) {
          if (bytes == null || bytes.isEmpty) return buildFallback();
          return CircleAvatar(
            radius: radius,
            backgroundImage: MemoryImage(bytes),
          );
        },
      );
    }

    // Jika berupa base64 data URI
    if (photoUrl!.startsWith('data:image')) {
      try {
        final commaIndex = photoUrl!.indexOf(',');
        final base64Data = commaIndex != -1 ? photoUrl!.substring(commaIndex + 1) : photoUrl!;
        final bytes = base64Decode(base64Data);
        return CircleAvatar(
          radius: radius,
          backgroundImage: MemoryImage(bytes),
        );
      } catch (_) {
        return buildFallback();
      }
    }

    // Jika URL jaringan
    return CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primaryContainer,
      backgroundImage: NetworkImage(photoUrl!),
      onBackgroundImageError: (_, _) {},
    );
  }
}
