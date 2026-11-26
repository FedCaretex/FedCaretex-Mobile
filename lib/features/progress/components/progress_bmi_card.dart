/// ====================================================================
/// File: progress_bmi_card.dart
/// --------------------------------------------------------------------
/// Komponen Kartu Analisis Status BMI Pasien di Layar Perkembangan
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class ProgressBmiCard extends StatelessWidget {
  final double bmi;

  const ProgressBmiCard({super.key, required this.bmi});

  @override
  Widget build(BuildContext context) {
    String category;
    Color statusColor;
    if (bmi < 18.5) {
      category = 'Kurus';
      statusColor = AppColors.info;
    } else if (bmi <= 24.9) {
      category = 'Normal';
      statusColor = AppColors.success;
    } else if (bmi <= 29.9) {
      category = 'Kelebihan BB';
      statusColor = AppColors.warning;
    } else {
      category = 'Obesitas';
      statusColor = AppColors.error;
    }

    final progress = (bmi / 40.0).clamp(0.1, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBlue,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.monitor_weight_rounded,
                    color: AppColors.info, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                'Indeks Massa Tubuh (BMI)',
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                bmi.toStringAsFixed(1),
                style: GoogleFonts.inter(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    category,
                    style: GoogleFonts.quicksand(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.5),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kurus <18.5',
                  style: GoogleFonts.quicksand(
                      fontSize: 10, color: AppColors.textSecondaryLight)),
              Text('Normal 18.5-24.9',
                  style: GoogleFonts.quicksand(
                      fontSize: 10,
                      color: AppColors.success,
                      fontWeight: FontWeight.bold)),
              Text('Obesitas 30+',
                  style: GoogleFonts.quicksand(
                      fontSize: 10, color: AppColors.textSecondaryLight)),
            ],
          ),
        ],
      ),
    );
  }
}
