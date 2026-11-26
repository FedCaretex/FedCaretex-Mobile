/// ====================================================================
/// File: cardio_detail_screen.dart
/// --------------------------------------------------------------------
/// Layar Detail Detak Jantung & Tekanan Darah (Samsung Health Style)
/// Dilengkapi Pengukuran Otomatis Live Sensor, Rentang Harian & Zona HR.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/fade_in.dart';
import '../services/wellness_tracker_provider.dart';

class CardioDetailScreen extends ConsumerWidget {
  const CardioDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wellnessTrackerProvider);
    final notifier = ref.read(wellnessTrackerProvider.notifier);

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
          'Kesehatan Jantung (Samsung Health)',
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
            // Hero Card: Real-time BPM & Gelombang Denyut
            FadeInUp(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.pinkGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Detak Jantung Terkini',
                                  style: GoogleFonts.quicksand(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${state.currentBpm}',
                                    style: GoogleFonts.inter(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('bpm', style: GoogleFonts.quicksand(color: Colors.white, fontSize: 16)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text('Status: Normal (Istirahat)',
                                    style: GoogleFonts.quicksand(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.favorite_rounded, size: 48, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Tombol Ukur Denyut Jantung Otomatis
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: state.isMeasuringHeartRate
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                              )
                            : const Icon(Icons.sensors_rounded, size: 18),
                        label: Text(
                          state.isMeasuringHeartRate
                              ? 'Mengukur Sensor: ${(state.measurementProgress * 100).toInt()}%...'
                              : 'Ukur Ulang Detak Jantung Otomatis',
                          style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        onPressed: state.isMeasuringHeartRate
                            ? null
                            : () {
                                notifier.measureHeartRate(onComplete: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Pengukuran denyut selesai: ${state.currentBpm} bpm.')),
                                  );
                                });
                              },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rentang Harian: Minimum, Rata-rata, Maksimum
            FadeInUp(
              delay: const Duration(milliseconds: 80),
              child: Row(
                children: [
                  Expanded(child: _statBox('Terendah', '${state.minBpm} bpm', Icons.arrow_downward_rounded, AppColors.cardMint)),
                  const SizedBox(width: 10),
                  Expanded(child: _statBox('Rata-rata', '${state.currentBpm} bpm', Icons.favorite_border_rounded, AppColors.cardPink)),
                  const SizedBox(width: 10),
                  Expanded(child: _statBox('Tertinggi', '${state.maxBpm} bpm', Icons.arrow_upward_rounded, AppColors.cardPeach)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Modul Tekanan Darah (Tensi JNC-8)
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Tekanan Darah (Tensi)',
                            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 16)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Optimal',
                              style: GoogleFonts.quicksand(
                                  color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _bpBox('Sistolik', '${state.systolic}', 'mmHg'),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('/', style: TextStyle(fontSize: 28, color: Colors.black26)),
                        ),
                        _bpBox('Diastolik', '${state.diastolic}', 'mmHg'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Zona Denyut Jantung Klinis
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Zona Denyut Jantung Klinis',
                        style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 14),
                    _zoneRow('Istirahat (< 60 bpm)', 'Kondisi rileks saat tidur atau duduk santai', AppColors.info),
                    _zoneRow('Optimal (60 - 100 bpm)', 'Rentang sehat aktivitas harian normal', AppColors.success),
                    _zoneRow('Fat Burn (100 - 130 bpm)', 'Sensitivitas insulin teraktivasi maksimal', AppColors.warning),
                    _zoneRow('Intensitas Tinggi (> 130 bpm)', 'Latihan kardio berat berdurasi pendek', AppColors.error),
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

  Widget _statBox(String label, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primaryDark),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.quicksand(fontSize: 10.5, color: AppColors.textSecondaryLight)),
          Text(val, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _bpBox(String label, String val, String unit) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.quicksand(fontSize: 11, color: AppColors.textSecondaryLight)),
            Text(val, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(unit, style: GoogleFonts.quicksand(fontSize: 10, color: AppColors.textSecondaryLight)),
          ],
        ),
      ),
    );
  }

  Widget _zoneRow(String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 8, height: 8, margin: const EdgeInsets.only(top: 5), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(desc, style: GoogleFonts.quicksand(fontSize: 11, color: AppColors.textSecondaryLight)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
