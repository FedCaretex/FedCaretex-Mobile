/// ====================================================================
/// File: risk_result_card.dart
/// --------------------------------------------------------------------
/// Komponen Kartu Hasil Skor Risiko Pradiabetes FL (0-100%)
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/prediction_models.dart';

class RiskResultCard extends StatelessWidget {
  final PredictionResult result;
  const RiskResultCard({super.key, required this.result});

  Color get _color {
    final cat = result.category.toLowerCase();
    switch (cat) {
      case 'rendah':
        return AppColors.success;
      case 'tinggi':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Text('Skor risiko',
              style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondaryLight)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: result.riskScore),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return Text(
                value.toStringAsFixed(0),
                style: GoogleFonts.inter(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: _color,
                ),
              );
            },
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Risiko ${result.category.toLowerCase()}',
              style: GoogleFonts.quicksand(
                  color: _color, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            result.message,
            textAlign: TextAlign.center,
            style: GoogleFonts.quicksand(
              fontSize: 13,
              height: 1.45,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${result.source == 'device' ? 'Dihitung di perangkat' : 'Dihitung di server'}'
            ' · model v${result.modelVersion}',
            style: GoogleFonts.quicksand(
                fontSize: 11, color: AppColors.textSecondaryLight),
          ),
        ],
      ),
    );
  }
}
