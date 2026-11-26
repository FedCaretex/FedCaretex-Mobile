/// ====================================================================
/// File: sleep_detail_screen.dart
/// --------------------------------------------------------------------
/// Layar Analisis Tidur & Irama Sirkadian (Samsung Health Style)
/// Dilengkapi Sleep Score (0-100), 4 Fase Tidur & Puasa Pankreas.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/fade_in.dart';
import '../services/wellness_tracker_provider.dart';

class SleepDetailScreen extends ConsumerWidget {
  const SleepDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wellnessTrackerProvider);
    final totalMinutes = state.deepMinutes + state.lightMinutes + state.remMinutes + state.awakeMinutes;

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
          'Analisis Tidur (Samsung Health)',
          style: GoogleFonts.quicksand(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Card: Sleep Score (Samsung Health Style)
            FadeInUp(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.mintGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Skor Tidur Semalam',
                              style: GoogleFonts.quicksand(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text('${state.sleepScore}',
                                  style: GoogleFonts.inter(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 6),
                              Text('/ 100', style: GoogleFonts.quicksand(color: Colors.white70, fontSize: 16)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text('Pemulihan Tubuh: Sangat Baik',
                                style: GoogleFonts.quicksand(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.bedtime_rounded, size: 56, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Jadwal Sirkadian: Waktu Tidur & Bangun
            FadeInUp(
              delay: const Duration(milliseconds: 80),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Jadwal Waktu Sirkadian',
                            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('${state.sleepHours} Jam Total',
                            style: GoogleFonts.quicksand(
                                fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _scheduleBox('Waktu Masuk Tidur', state.bedTime, Icons.nightlight_round, AppColors.cardIndigo),
                        const SizedBox(width: 12),
                        _scheduleBox('Waktu Bangun Pagi', state.wakeTime, Icons.wb_sunny_rounded, AppColors.cardPeach),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4 Fase Hipnogram Tidur (Samsung Health Sleep Stage Breakdown)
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
                    Text('Fase Tidur (Sleep Stages)',
                        style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 14),

                    // Multi-segmented bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        children: [
                          Expanded(flex: state.deepMinutes, child: Container(height: 14, color: const Color(0xFF1E3A8A))),
                          Expanded(flex: state.lightMinutes, child: Container(height: 14, color: const Color(0xFF3B82F6))),
                          Expanded(flex: state.remMinutes, child: Container(height: 14, color: const Color(0xFF8B5CF6))),
                          Expanded(flex: state.awakeMinutes, child: Container(height: 14, color: const Color(0xFFF87171))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _stageItem('Tidur Nyenyak (Deep Sleep)', '${state.deepMinutes} mnt', 'Regenerasi sel pankreas & hormon', const Color(0xFF1E3A8A), totalMinutes),
                    _stageItem('Tidur Ringan (Light Sleep)', '${state.lightMinutes} mnt', 'Pemulihan fisik dasar & energi', const Color(0xFF3B82F6), totalMinutes),
                    _stageItem('Fase Mimpi (REM Sleep)', '${state.remMinutes} mnt', 'Kesehatan memori & kognitif otak', const Color(0xFF8B5CF6), totalMinutes),
                    _stageItem('Terbangun (Awake)', '${state.awakeMinutes} mnt', 'Gerakan alami mikro selama tidur', const Color(0xFFF87171), totalMinutes),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Jendela Puasa Alami Pankreas (Nightly Fasting Window)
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
                    const Icon(Icons.restaurant_outlined, color: AppColors.primaryDark, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Jendela Istirahat Pankreas (11.5 Jam)',
                              style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(
                            'Puasa alami malam hari (dari makan malam pukul 19:30 hingga sarapan pukul 07:00) memberi waktu istirahat sel beta pankreas dalam memproduksi insulin.',
                            style: GoogleFonts.quicksand(fontSize: 12, height: 1.4, color: AppColors.textSecondaryLight),
                          ),
                        ],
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

  Widget _scheduleBox(String label, String time, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.primary),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.quicksand(fontSize: 10.5, color: AppColors.textSecondaryLight)),
                Text(time, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stageItem(String label, String dur, String note, Color dotColor, int totalMin) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(dur, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                Text(note, style: GoogleFonts.quicksand(fontSize: 11, color: AppColors.textSecondaryLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
