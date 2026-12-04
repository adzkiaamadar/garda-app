import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/examination_model.dart';

class HealthTrendChart extends StatelessWidget {
  final List<ExaminationModel> examinations; // Urut dari terlama ke terbaru untuk grafik

  const HealthTrendChart({super.key, required this.examinations});

  @override
  Widget build(BuildContext context) {
    if (examinations.isEmpty) {
      return const SizedBox.shrink();
    }

    if (examinations.length == 1) {
      final scheme = Theme.of(context).colorScheme;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: context.gradients.matteCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.show_chart_rounded, color: AppColors.primaryBlue, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Grafik tren akan muncul setelah ada minimal 2 bulan pemeriksaan.',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }

    // Ambil data berat badan (terlama ke terbaru)
    final weightData = examinations.map((e) => e.weight).toList();
    final labels = examinations.map((e) {
      const shortMonths = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return (e.month >= 1 && e.month <= 12) ? shortMonths[e.month] : '${e.month}';
    }).toList();

    final minWeight = (weightData.reduce((a, b) => a < b ? a : b) - 2).clamp(0.0, 200.0);
    final maxWeight = weightData.reduce((a, b) => a > b ? a : b) + 2;

    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: context.gradients.matteCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tren Berat Badan (kg)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: scheme.onSurface),
              ),
              const Icon(Icons.trending_up_rounded, color: AppColors.primaryBlue, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              painter: _LineChartPainter(
                values: weightData,
                labels: labels,
                minVal: minWeight,
                maxVal: maxWeight,
                textColor: scheme.onSurface,
                mutedColor: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                'Pemeriksaan Terakhir: ${weightData.last} kg (${labels.last})',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final double minVal;
  final double maxVal;
  final Color textColor;
  final Color mutedColor;

  _LineChartPainter({
    required this.values,
    required this.labels,
    required this.minVal,
    required this.maxVal,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paintLine = Paint()
      ..color = AppColors.primaryBlue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintFill = Paint()
      ..color = AppColors.primaryBlue.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final paintDot = Paint()
      ..color = AppColors.primaryBlue
      ..style = PaintingStyle.fill;

    final paintDotCenter = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final double availableWidth = size.width - 40;
    final double stepX = values.length > 1 ? availableWidth / (values.length - 1) : availableWidth;
    final double rangeY = (maxVal - minVal) == 0 ? 1 : (maxVal - minVal);

    final List<Offset> points = [];

    for (int i = 0; i < values.length; i++) {
      final x = 20 + (i * stepX);
      final normalized = (values[i] - minVal) / rangeY;
      final y = size.height - 24 - (normalized * (size.height - 40));
      points.add(Offset(x, y));
    }

    // Gambar fill di bawah grafik
    final Path pathFill = Path();
    pathFill.moveTo(points.first.dx, size.height - 20);
    for (var pt in points) {
      pathFill.lineTo(pt.dx, pt.dy);
    }
    pathFill.lineTo(points.last.dx, size.height - 20);
    pathFill.close();
    canvas.drawPath(pathFill, paintFill);

    // Gambar garis
    final Path pathLine = Path();
    pathLine.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      pathLine.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(pathLine, paintLine);

    // Gambar titik nilai & label
    for (int i = 0; i < points.length; i++) {
      final pt = points[i];

      // Titik lingkaran
      canvas.drawCircle(pt, 5, paintDot);
      canvas.drawCircle(pt, 2.5, paintDotCenter);

      // Angka berat badan di atas titik
      textPainter.text = TextSpan(
        text: '${values[i]}',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(pt.dx - (textPainter.width / 2), pt.dy - 16));

      // Label bulan di bawah garis
      textPainter.text = TextSpan(
        text: labels[i],
        style: TextStyle(fontSize: 10, color: mutedColor),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(pt.dx - (textPainter.width / 2), size.height - 14));
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => true;
}
