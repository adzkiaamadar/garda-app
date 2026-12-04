// import 'dart:convert';
// import 'dart:typed_data';

// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../core/theme.dart';
// import '../models/student_model.dart';
// import '../models/examination_model.dart';

// class PosterTemplate extends StatelessWidget {
//   final StudentModel student;
//   final ExaminationModel examination;
//   final Uint8List? photoBytes;

//   const PosterTemplate({
//     super.key,
//     required this.student,
//     required this.examination,
//     this.photoBytes,
//   });

//   String get _weightText =>
//       examination.weight.toStringAsFixed(1).replaceAll('.', ',');

//   String get _heightText =>
//       examination.height.toStringAsFixed(0);

//   String get _temperatureText =>
//       examination.temperature.toStringAsFixed(1).replaceAll('.', ',');

//   String get _initials {
//     final name = student.name.trim();

//     if (name.isEmpty) return '?';

//     return name
//         .split(' ')
//         .where((e) => e.isNotEmpty)
//         .map((e) => e[0])
//         .take(2)
//         .join()
//         .toUpperCase();
//   }

//   ImageProvider? get _photoProvider {
//     if (photoBytes != null && photoBytes!.isNotEmpty) {
//       return MemoryImage(photoBytes!);
//     }

//     final photoUrl = student.photoUrl;

//     if (photoUrl == null || photoUrl.trim().isEmpty || photoUrl == 'blob') {
//       return null;
//     }

//     if (photoUrl.startsWith('data:image')) {
//       try {
//         final commaIndex = photoUrl.indexOf(',');
//         final base64Data = commaIndex != -1
//             ? photoUrl.substring(commaIndex + 1)
//             : photoUrl;

//         return MemoryImage(base64Decode(base64Data));
//       } catch (_) {
//         return null;
//       }
//     }

//     return NetworkImage(photoUrl);
//   }

//   Widget _buildPhoto() {
//     final provider = _photoProvider;

//     return ClipRRect(
//       borderRadius: BorderRadius.circular(16),
//       child: Container(
//         width: double.infinity,
//         height: double.infinity,
//         color: const Color(0xFF1D4ED8),
//         child: provider != null
//             ? Image(
//                 image: provider,
//                 width: double.infinity,
//                 height: double.infinity,
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) {
//                   return _buildPhotoFallback();
//                 },
//               )
//             : _buildPhotoFallback(),
//       ),
//     );
//   }

//   Widget _buildPhotoFallback() {
//     return Center(
//       child: Text(
//         _initials,
//         style: const TextStyle(
//           fontSize: 64,
//           fontWeight: FontWeight.w800,
//           color: Colors.white,
//         ),
//       ),
//     );
//   }

//   Widget _buildProfileCard() {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         gradient: AppColors.primaryBlueGradient,
//         borderRadius: BorderRadius.circular(22),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           // Header kartu profil
//           Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 5,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: 0.2),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Text(
//                   'PROFIL SISWI',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w800,
//                     letterSpacing: 0.7,
//                   ),
//                 ),
//               ),

//           const SizedBox(height: 12),

//           // Foto menjadi elemen utama kartu
//           Expanded(
//             child: Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(
//                   color: Colors.white.withValues(alpha: 0.85),
//                   width: 2,
//                 ),
//               ),
//               child: _buildPhoto(),
//             ),
//           ),

//           const SizedBox(height: 12),

//           // Identitas siswi
//           Text(
//             student.name,
//             textAlign: TextAlign.center,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 19,
//               fontWeight: FontWeight.w800,
//               height: 1.2,
//             ),
//           ),

//           const SizedBox(height: 5),

//           Text(
//             '${student.grade} • Kamar ${student.room}',
//             textAlign: TextAlign.center,
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//             style: TextStyle(
//               color: Colors.white.withValues(alpha: 0.85),
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildVitalColumn() {
//     return Column(
//       children: [
//         Expanded(
//           child: _VitalMiniCard(
//             icon: Icons.monitor_weight_outlined,
//             label: 'Berat Badan',
//             value: '$_weightText kg',
//             iconColor: AppColors.accentBlue,
//           ),
//         ),
//         const SizedBox(height: 10),
//         Expanded(
//           child: _VitalMiniCard(
//             icon: Icons.height_rounded,
//             label: 'Tinggi Badan',
//             value: '$_heightText cm',
//             iconColor: AppColors.statusWatch,
//           ),
//         ),
//         const SizedBox(height: 10),
//         Expanded(
//           child: _VitalMiniCard(
//             icon: Icons.favorite_border_rounded,
//             label: 'Tekanan Darah',
//             value: '${examination.bloodPressure} mmHg',
//             iconColor: AppColors.statusIdeal,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildNotes() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         gradient: AppColors.darkMatteCardGradient,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: AppColors.darkBorder),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Row(
//             children: [
//               Icon(
//                 Icons.notes_rounded,
//                 color: AppColors.accentBlue,
//                 size: 18,
//               ),
//               SizedBox(width: 8),
//               Text(
//                 'Catatan',
//                 style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Text(
//             examination.notes.isNotEmpty
//                 ? examination.notes
//                 : 'Belum ada catatan pemeriksaan.',
//             style: const TextStyle(
//               fontSize: 12,
//               height: 1.5,
//               color: AppColors.darkTextSecondary,
//             ),
//             maxLines: 3,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       // A4 Portrait
//       width: 595,
//       height: 842,
//       decoration: BoxDecoration(
//         color: AppColors.darkBackground,
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(
//           color: AppColors.darkBorder,
//           width: 1.5,
//         ),
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: Stack(
//         children: [
//           Positioned(
//             top: -100,
//             left: -60,
//             right: -60,
//             height: 350,
//             child: DecoratedBox(
//               decoration: BoxDecoration(
//                 gradient: RadialGradient(
//                   center: const Alignment(0, -0.3),
//                   radius: 1.2,
//                   colors: [
//                     AppColors.primaryBlue.withAlpha(130),
//                     AppColors.primaryBlue.withAlpha(35),
//                     Colors.transparent,
//                   ],
//                 ),
//               ),
//             ),
//           ),

//           Padding(
//             padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 // 1. Header
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: AppColors.darkSurfaceNav,
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: AppColors.darkBorder,
//                             ),
//                           ),
//                           child: const Icon(
//                             Icons.shield_outlined,
//                             size: 19,
//                             color: AppColors.accentBlue,
//                           ),
//                         ),
//                         const SizedBox(width: 10),
//                         const Text(
//                           'GARDA',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w800,
//                             letterSpacing: 1.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 7,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.darkSurfaceNav,
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(
//                           color: AppColors.darkBorder,
//                         ),
//                       ),
//                       child: Text(
//                         examination.periodString,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 18),

//                 // 2. Judul poster
//                 const Center(
//                   child: Text(
//                     'Laporan Kesehatan Siswi',
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 23,
//                       fontWeight: FontWeight.w800,
//                       letterSpacing: -0.4,
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // 3. Profil dan data kesehatan utama
//                 SizedBox(
//                   height: 390,
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       Expanded(
//                         flex: 10,
//                         child: _buildProfileCard(),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         flex: 10,
//                         child: _buildVitalColumn(),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 14),

//                 // 4. Data kesehatan tambahan
//                 Expanded(
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: _VitalMiniCard(
//                           icon: Icons.air_rounded,
//                           label: 'SpO2',
//                           value: '${examination.spo2}%',
//                           iconColor: AppColors.accentBlue,
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _VitalMiniCard(
//                           icon: Icons.thermostat_rounded,
//                           label: 'Suhu Tubuh',
//                           value: '$_temperatureText°C',
//                           iconColor: AppColors.statusWatch,
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _VitalMiniCard(
//                           icon: Icons.favorite_border_rounded,
//                           label: 'Denyut Nadi',
//                           value: '${examination.pulse} bpm',
//                           iconColor: const Color(0xFF60A5FA),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 14),

//                 // 5. Catatan Ustadzah
//                 _buildNotes(),

//                 const SizedBox(height: 14),

//                 // 6. Footer
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Expanded(
//                       child: Text(
//                         'Diperiksa: ${DateFormat('d MMM yyyy', 'id').format(examination.examinationDate)}',
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.darkTextMuted,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                     const Text(
//                       'Unit Kesehatan Asrama • Garda App',
//                       textAlign: TextAlign.right,
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: AppColors.darkTextMuted,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// Kartu metrik kesehatan
// class _VitalMiniCard extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;
//   final Color iconColor;

//   const _VitalMiniCard({
//     required this.icon,
//     required this.label,
//     required this.value,
//     required this.iconColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         gradient: AppColors.darkMatteCardGradient,
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(
//           color: AppColors.darkBorder,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 icon,
//                 size: 17,
//                 color: iconColor,
//               ),
//               const SizedBox(width: 7),
//               Expanded(
//                 child: Text(
//                   label,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.darkTextSecondary,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           FittedBox(
//             fit: BoxFit.scaleDown,
//             alignment: Alignment.centerLeft,
//             child: Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 23,
//                 fontWeight: FontWeight.w800,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../models/student_model.dart';
import '../models/examination_model.dart';

class PosterTemplate extends StatelessWidget {
  final StudentModel student;
  final ExaminationModel examination;
  final Uint8List? photoBytes;

  const PosterTemplate({
    super.key,
    required this.student,
    required this.examination,
    this.photoBytes,
  });

  String get _weightText =>
      examination.weight.toStringAsFixed(1).replaceAll('.', ',');

  String get _heightText =>
      examination.height.toStringAsFixed(0);

  String get _temperatureText =>
      examination.temperature.toStringAsFixed(1).replaceAll('.', ',');

  String get _initials {
    final name = student.name.trim();

    if (name.isEmpty) return '?';

    return name
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => e[0])
        .take(2)
        .join()
        .toUpperCase();
  }

  ImageProvider? get _photoProvider {
    if (photoBytes != null && photoBytes!.isNotEmpty) {
      return MemoryImage(photoBytes!);
    }

    final photoUrl = student.photoUrl;

    if (photoUrl == null || photoUrl.trim().isEmpty || photoUrl == 'blob') {
      return null;
    }

    if (photoUrl.startsWith('data:image')) {
      try {
        final commaIndex = photoUrl.indexOf(',');
        final base64Data = commaIndex != -1
            ? photoUrl.substring(commaIndex + 1)
            : photoUrl;

        return MemoryImage(base64Decode(base64Data));
      } catch (_) {
        return null;
      }
    }

    return NetworkImage(photoUrl);
  }

  Widget _buildPhoto() {
    final provider = _photoProvider;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFF1D4ED8),
        child: provider != null
            ? Image(
                image: provider,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildPhotoFallback();
                },
              )
            : _buildPhotoFallback(),
      ),
    );
  }

  Widget _buildPhotoFallback() {
    return Center(
      child: Text(
        _initials,
        style: const TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: AppColors.primaryBlueGradient,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header kartu profil
          Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'PROFIL SISWI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),

          const SizedBox(height: 12),

          // Foto menjadi elemen utama kartu
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 2,
                ),
              ),
              child: _buildPhoto(),
            ),
          ),

          const SizedBox(height: 12),

          // Identitas siswi
          Text(
            student.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            '${student.grade} • Kamar ${student.room}',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVitalColumn() {
    return Column(
      children: [
        Expanded(
          child: _VitalMiniCard(
            icon: Icons.monitor_weight_outlined,
            label: 'Berat Badan',
            value: '$_weightText kg',
            iconColor: AppColors.accentBlue,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _VitalMiniCard(
            icon: Icons.height_rounded,
            label: 'Tinggi Badan',
            value: '$_heightText cm',
            iconColor: AppColors.statusWatch,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: _VitalMiniCard(
            icon: Icons.favorite_border_rounded,
            label: 'Tekanan Darah',
            value: '${examination.bloodPressure} mmHg',
            iconColor: AppColors.statusIdeal,
          ),
        ),
      ],
    );
  }

  Widget _buildNotes(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: context.gradients.matteCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.notes_rounded,
                color: AppColors.accentBlue,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Catatan Ustadzah',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            examination.notes.isNotEmpty
                ? examination.notes
                : 'Belum ada catatan pemeriksaan.',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      // A4 Portrait
      width: 595,
      height: 842,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.outline,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -100,
            left: -60,
            right: -60,
            height: 350,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.3),
                  radius: 1.2,
                  colors: [
                    AppColors.primaryBlue.withAlpha(isDark ? 130 : 75),
                    AppColors.primaryBlue.withAlpha(isDark ? 35 : 18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.outline,
                            ),
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            size: 19,
                            color: AppColors.accentBlue,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'GARDA',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colors.outline,
                        ),
                      ),
                      child: Text(
                        examination.periodString,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // 2. Judul poster
                Center(
                  child: Text(
                    'Laporan Kesehatan Siswi',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 3. Profil dan data kesehatan utama
                SizedBox(
                  height: 390,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 10,
                        child: _buildProfileCard(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 10,
                        child: _buildVitalColumn(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4. Data kesehatan tambahan
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: _VitalMiniCard(
                          icon: Icons.air_rounded,
                          label: 'SpO2',
                          value: '${examination.spo2}%',
                          iconColor: AppColors.accentBlue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _VitalMiniCard(
                          icon: Icons.thermostat_rounded,
                          label: 'Suhu Tubuh',
                          value: '$_temperatureText°C',
                          iconColor: AppColors.statusWatch,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _VitalMiniCard(
                          icon: Icons.favorite_border_rounded,
                          label: 'Denyut Nadi',
                          value: '${examination.pulse} bpm',
                          iconColor: const Color(0xFF60A5FA),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 5. Catatan Ustadzah
                _buildNotes(context),

                const SizedBox(height: 14),

                // 6. Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Diperiksa: ${DateFormat('d MMM yyyy', 'id').format(examination.examinationDate)}',
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.onSurfaceVariant.withValues(alpha: 0.75),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      'Unit Kesehatan Asrama • Garda App',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10,
                        color: colors.onSurfaceVariant.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu metrik kesehatan
class _VitalMiniCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  const _VitalMiniCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: context.gradients.matteCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 17,
                color: iconColor,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}


