/// ====================================================================
/// File: progress_screen.dart
/// --------------------------------------------------------------------
/// Layar Perkembangan Pasien & Grafik Kesehatan Terintegrasi
/// Modular, bersih, dan memuat subkomponen yang terisolasi.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/fade_in.dart';
import '../medication/medication_screen.dart';
import '../prediction/services/prediction_provider.dart';
import 'components/progress_bmi_card.dart';
import 'components/progress_chart_card.dart';
import 'components/progress_pill_chip.dart';
import 'components/progress_timeline.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final predState = ref.watch(predictionProvider);
    final meds = ref.watch(medicationProvider);
    final lastInput = predState.lastInput;
    final lastResult = predState.result;

    final lastGlucose = lastInput?.bloodGlucose.toInt() ?? 100;
    final glucoseData = [88, 92, 95, 102, 94, 98, lastGlucose];
    final bmiVal = lastInput?.bmi ?? 23.4;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              FadeInUp(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Perkembangan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.quicksand(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const ProgressPillChip(label: 'Minggu Ini', active: true),
                    const SizedBox(width: 8),
                    const ProgressPillChip(label: 'Bulan', active: false),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              FadeInUp(
                delay: const Duration(milliseconds: 80),
                child: Text(
                  'Pantau kondisi tubuh & risiko pradiabetes Anda',
                  style: GoogleFonts.quicksand(
                    fontSize: 13,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              FadeInUp(
                delay: const Duration(milliseconds: 140),
                child: ProgressChartCard(
                  title: 'Glukosa Darah',
                  subtitle: lastInput != null ? 'Data terkini: $lastGlucose mg/dL' : 'mg/dL, 7 hari terakhir',
                  color: AppColors.cardMint,
                  icon: Icons.water_drop_rounded,
                  iconColor: AppColors.success,
                  chartData: glucoseData,
                  unit: 'mg/dL',
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: ProgressChartCard(
                  title: 'Detak Jantung & Vaskular',
                  subtitle: lastInput?.heartDisease == 1
                      ? 'Perlu pemantauan kardiovaskular berkala'
                      : 'Kondisi ritme stabil (bpm)',
                  color: AppColors.cardPink,
                  icon: Icons.favorite_rounded,
                  iconColor: AppColors.error,
                  chartData: const [72, 68, 75, 80, 70, 74, 72],
                  unit: 'bpm',
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 260),
                child: ProgressBmiCard(bmi: bmiVal),
              ),
              const SizedBox(height: 20),

              Text(
                'Riwayat Aktivitas & Catatan',
                style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 14),
              ProgressTimeline(lastResult: lastResult, meds: meds),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
