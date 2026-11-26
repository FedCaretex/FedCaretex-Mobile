/// ====================================================================
/// File: bmi_detail_screen.dart
/// --------------------------------------------------------------------
/// Detail Modul Indeks Massa Tubuh (BMI) & Komposisi Metabolik
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/fade_in.dart';
import '../../prediction/services/prediction_provider.dart';
import '../../profile/services/profile_provider.dart';

class BmiDetailScreen extends ConsumerWidget {
  const BmiDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final predState = ref.watch(predictionProvider);
    final profile = ref.watch(profileProvider);

    final bmi = predState.lastInput?.bmi ?? profile.bmi;
    final height = profile.height;
    // Rumus Broca berat badan ideal: (TB - 100) - ((TB - 100) * 10%)
    final idealWeight = (height - 100) - ((height - 100) * 0.10);

    String category;
    Color statusColor;
    if (bmi < 18.5) {
      category = 'Kurus (Underweight)';
      statusColor = AppColors.info;
    } else if (bmi <= 24.9) {
      category = 'Normal / Ideal';
      statusColor = AppColors.success;
    } else if (bmi <= 29.9) {
      category = 'Kelebihan Berat (Overweight)';
      statusColor = AppColors.warning;
    } else {
      category = 'Obesitas (Tinggi Risiko)';
      statusColor = AppColors.error;
    }

    final progress = (bmi / 40.0).clamp(0.1, 1.0);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textPrimaryLight, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Indeks Massa Tubuh (BMI)',
          style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInUp(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.coralGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Skor Indeks Massa Tubuh',
                        style: GoogleFonts.quicksand(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(bmi.toStringAsFixed(1),
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 44, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Text('kg/m²', style: GoogleFonts.quicksand(color: Colors.white, fontSize: 14)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white70, width: 1),
                          ),
                          child: Text(category,
                              style: GoogleFonts.quicksand(
                                  color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: Colors.white.withValues(alpha: 0.35),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeInUp(
              delay: const Duration(milliseconds: 80),
              child: Row(
                children: [
                  Expanded(
                    child: _infoBox(
                      'Tinggi Pasien',
                      '${height.toInt()} cm',
                      Icons.height_rounded,
                      AppColors.cardBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _infoBox(
                      'BB Ideal Broca',
                      '${idealWeight.toStringAsFixed(1)} kg',
                      Icons.fitness_center_rounded,
                      AppColors.cardMint,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FadeInUp(
              delay: const Duration(milliseconds: 140),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Rentang Klasifikasi WHO',
                        style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 14),
                    _rangeRow('< 18.5', 'Berat Badan Kurang (Underweight)', AppColors.info),
                    _rangeRow('18.5 - 24.9', 'Berat Badan Normal (Optimal)', AppColors.success),
                    _rangeRow('25.0 - 29.9', 'Kelebihan Berat Badan (Overweight)', AppColors.warning),
                    _rangeRow('≥ 30.0', 'Obesitas (Tinggi Risiko Diabetes)', AppColors.error),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardPeach,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Studi klinis Diabetes Prevention Program (DPP) membuktikan bahwa penurunan 5-7% berat badan pada pasien overweight dapat memangkas risiko progresi pradiabetes hingga 58%.',
                        style: GoogleFonts.quicksand(fontSize: 12.5, height: 1.45, color: AppColors.textPrimaryLight),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primaryDark),
          const SizedBox(height: 8),
          Text(title, style: GoogleFonts.quicksand(fontSize: 11, color: AppColors.textSecondaryLight)),
          Text(val, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight)),
        ],
      ),
    );
  }

  Widget _rangeRow(String range, String desc, Color dotColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: Text(range, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          Expanded(
            child: Text(desc, style: GoogleFonts.quicksand(fontSize: 12, color: AppColors.textSecondaryLight)),
          ),
        ],
      ),
    );
  }
}
