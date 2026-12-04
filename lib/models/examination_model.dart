import 'package:cloud_firestore/cloud_firestore.dart';

class ExaminationModel {
  final String id;
  final String studentId;
  final String studentName;
  final String studentNis;
  final String studentGrade;
  final String studentRoom;
  final String? studentPhotoUrl;
  final double weight; // kg
  final double height; // cm
  final int systolic; // mmHg
  final int diastolic; // mmHg
  final int spo2; // %
  final double temperature; // °C
  final int pulse; // bpm
  final String notes;
  final int month;
  final int year;
  final DateTime examinationDate;
  final DateTime createdAt;

  ExaminationModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentNis,
    required this.studentGrade,
    required this.studentRoom,
    this.studentPhotoUrl,
    required this.weight,
    required this.height,
    required this.systolic,
    required this.diastolic,
    required this.spo2,
    required this.temperature,
    required this.pulse,
    required this.notes,
    required this.month,
    required this.year,
    required this.examinationDate,
    required this.createdAt,
  });

  String get bloodPressure => '$systolic/$diastolic';

  /// Periode string format "MMMM yyyy"
  String get periodString {
    const monthNames = [
      '',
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
    final m = (month >= 1 && month <= 12) ? monthNames[month] : 'Bulan $month';
    return '$m $year';
  }

  /// Composite document ID untuk memastikan 1 pemeriksaan utama per siswi per bulan
  static String makeDocId(String studentId, int year, int month) =>
      '${studentId}_${year}_$month';

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'studentNis': studentNis,
      'studentGrade': studentGrade,
      'studentRoom': studentRoom,
      'studentPhotoUrl': studentPhotoUrl,
      'weight': weight,
      'height': height,
      'systolic': systolic,
      'diastolic': diastolic,
      'spo2': spo2,
      'temperature': temperature,
      'pulse': pulse,
      'notes': notes,
      'month': month,
      'year': year,
      'examinationDate': Timestamp.fromDate(examinationDate),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ExaminationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ExaminationModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      studentName: data['studentName'] as String? ?? '',
      studentNis: data['studentNis'] as String? ?? '',
      studentGrade: data['grade'] as String? ?? (data['studentGrade'] as String? ?? ''),
      studentRoom: data['room'] as String? ?? (data['studentRoom'] as String? ?? ''),
      studentPhotoUrl: data['studentPhotoUrl'] as String?,
      weight: (data['weight'] as num?)?.toDouble() ?? 0.0,
      height: (data['height'] as num?)?.toDouble() ?? 0.0,
      systolic: (data['systolic'] as num?)?.toInt() ?? 120,
      diastolic: (data['diastolic'] as num?)?.toInt() ?? 80,
      spo2: (data['spo2'] as num?)?.toInt() ?? 98,
      temperature: (data['temperature'] as num?)?.toDouble() ?? 36.5,
      pulse: (data['pulse'] as num?)?.toInt() ?? 80,
      notes: data['notes'] as String? ?? '',
      month: (data['month'] as num?)?.toInt() ?? DateTime.now().month,
      year: (data['year'] as num?)?.toInt() ?? DateTime.now().year,
      examinationDate: (data['examinationDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
