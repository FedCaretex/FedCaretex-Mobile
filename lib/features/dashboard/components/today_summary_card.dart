/// ====================================================================
/// File: today_summary_card.dart
/// --------------------------------------------------------------------
/// Komponen Kartu Ringkasan Data Klinis Pasien Hari Ini
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../prediction/services/prediction_provider.dart';

class TodaySummaryCard extends StatelessWidget {
  final PredictionState predState;
  final VoidCallback onSeeProgress;
  final VoidCallback onStartScreening;

  const TodaySummaryCard({
    super.key,
    required this.predState,
    required this.onSeeProgress,
    required this.onStartScreening,
  });

  @override
  Widget build(BuildContext context) {
    final result = predState.result;
    final input = predState.lastInput;

    final hasData = result != null && input != null;
    final glucoseText = hasData ? '${input.bloodGlucose.toInt()}' : '--';
    final bmiText = hasData ? input.bmi.toStringAsFixed(1) : '--';
    final heartText = hasData ? (input.heartDisease == 1 ? 'Risiko' : 'Normal') : '72';
    final riskText = hasData ? '${result.riskScore.toStringAsFixed(0)}%' : 'Belum dicek';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: hasData && result.category != 'rendah'
            ? AppColors.cardCoral
            : AppColors.cardRed,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_rounded, size: 18),
              const SizedBox(width: 8),
              Text(
                'Ringkasan Data Klinis',
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  hasData ? '$glucoseText mg/dL' : 'Siap Diisi',
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Macro(label: 'Glukosa', value: glucoseText, unit: 'mg/dL'),
              _Macro(label: 'BMI', value: bmiText, unit: 'kg/m²'),
              _Macro(label: 'Jantung', value: heartText, unit: ''),
              _Macro(label: 'Risiko FL', value: riskText, unit: ''),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                hasData ? 'Skrining terakhir tersimpan' : 'Belum ada data skrining',
                style: GoogleFonts.quicksand(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: hasData ? onSeeProgress : onStartScreening,
                child: Text(
                  hasData ? 'Lihat perkembangan →' : 'Mulai skrining →',
                  style: GoogleFonts.quicksand(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const _Macro({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.quicksand(
            fontSize: 11,
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryLight,
          ),
        ),
        if (unit.isNotEmpty)
          Text(
            unit,
            style: GoogleFonts.quicksand(
              fontSize: 9,
              color: AppColors.textSecondaryLight,
            ),
          ),
      ],
    );
  }
}
