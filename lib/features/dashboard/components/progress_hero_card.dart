/// ====================================================================
/// File: progress_hero_card.dart
/// --------------------------------------------------------------------
/// Komponen Hero Banner Progres Sehat & Ring Gauge Kebugaran
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../prediction/services/prediction_provider.dart';

class ProgressHeroCard extends StatelessWidget {
  final PredictionState predState;
  final VoidCallback onCheck;

  const ProgressHeroCard({
    super.key,
    required this.predState,
    required this.onCheck,
  });

  @override
  Widget build(BuildContext context) {
    final result = predState.result;

    final healthScore = result != null ? (100 - result.riskScore).clamp(0, 100).toDouble() : 78.0;
    final category = result?.category ?? 'belum diskrining';

    String headline;
    String description;
    Color ringColor;

    if (result == null) {
      headline = 'Kebugaran Metabolik';
      description = 'Lakukan skrining federasi untuk menghitung peluang risiko diabetes Anda secara privat.';
      ringColor = AppColors.primary;
    } else if (category == 'rendah') {
      headline = 'Kondisi Prima (Risiko Rendah)';
      description = 'Kadar glukosa & profil klinis Anda terkendali baik. Pertahankan pola makan seimbang.';
      ringColor = AppColors.success;
    } else if (category == 'sedang') {
      headline = 'Perhatian (Risiko Sedang)';
      description = 'Terdapat faktor risiko seperti glukosa atau BMI yang perlu dimonitor secara berkala.';
      ringColor = AppColors.warning;
    } else {
      headline = 'Waspada (Risiko Tinggi)';
      description = 'Disarankan untuk berkonsultasi dengan dokter untuk evaluasi klinis dan tes lab lanjutan.';
      ringColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardIndigo,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: GoogleFonts.quicksand(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onCheck,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      result == null ? 'Mulai Cek Risiko' : 'Cek Ulang Prediksi',
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 86,
            height: 86,
            child: CustomPaint(
              painter: _RingPainter(healthScore / 100.0, ringColor),
              child: Center(
                child: Text(
                  '${healthScore.toInt()}%',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.textPrimaryLight,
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

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  _RingPainter(this.value, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final bg = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, bg);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57,
      6.28 * value,
      false,
      fg,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.color != color;
}
