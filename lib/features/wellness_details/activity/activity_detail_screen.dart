/// ====================================================================
/// File: activity_detail_screen.dart
/// --------------------------------------------------------------------
/// Layar Detail Olahraga & Pedometer Otomatis (Samsung Health Style)
/// Dilengkapi Cincin Aktivitas Harian, Grafik Langkah per Jam & Zona Latihan.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/fade_in.dart';
import '../services/wellness_tracker_provider.dart';

class ActivityDetailScreen extends ConsumerWidget {
  const ActivityDetailScreen({super.key});

  void _showAddModal(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Catat Aktivitas Cepat',
                style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              _workoutItem('Jalan Cepat Pasca Makan', 20, 130, Icons.directions_walk_rounded, context, ref, ctx),
              _workoutItem('Bersepeda Santai', 30, 185, Icons.directions_bike_rounded, context, ref, ctx),
              _workoutItem('Senam Kebugaran Diabetes', 25, 160, Icons.self_improvement_rounded, context, ref, ctx),
            ],
          ),
        );
      },
    );
  }

  Widget _workoutItem(String name, int min, int cal, IconData icon, BuildContext context, WidgetRef ref, BuildContext sheetCtx) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.cardPeach, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(name, style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text('$min Menit • ~$cal kkal terbakar', style: GoogleFonts.quicksand(fontSize: 12)),
      trailing: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primary),
      onTap: () {
        ref.read(wellnessTrackerProvider.notifier).logWorkout(name, min, cal);
        Navigator.pop(sheetCtx);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Latihan "$name" berhasil dicatat ke sensor harian.')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wellnessTrackerProvider);
    final stepProgress = (state.todaySteps / state.targetSteps).clamp(0.0, 1.0);
    final hours = ['06', '08', '10', '12', '14', '16', '18', '20'];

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
          'Aktivitas Harian (Samsung Health)',
          style: GoogleFonts.quicksand(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddModal(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Catat Latihan', style: GoogleFonts.quicksand(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Sensor Otomatis
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: state.isAutoTrackingEnabled ? AppColors.cardMint : AppColors.cardYellow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: state.isAutoTrackingEnabled ? AppColors.success : AppColors.warning,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    state.isAutoTrackingEnabled
                        ? 'Sensor Pedometer Otomatis Aktif (Live Tracker)'
                        : 'Pelacakan Otomatis Ditunda',
                    style: GoogleFonts.quicksand(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  Switch(
                    value: state.isAutoTrackingEnabled,
                    activeColor: AppColors.primary,
                    onChanged: (val) {
                      ref.read(wellnessTrackerProvider.notifier).toggleAutoTracking(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Hero Card: Cincin Langkah Samsung Health Style
            FadeInUp(
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: AppColors.peachGradient,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Langkah Hari Ini',
                                style: GoogleFonts.quicksand(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(
                              '${state.todaySteps}',
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                            ),
                            Text('Target harian: ${state.targetSteps} langkah (${(stepProgress * 100).toInt()}%)',
                                style: GoogleFonts.quicksand(color: Colors.white.withValues(alpha: 0.9), fontSize: 12)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.directions_run_rounded, size: 40, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: stepProgress,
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

            // 3 Metrik Inti: Jarak, Kalori, Waktu Aktif
            FadeInUp(
              delay: const Duration(milliseconds: 80),
              child: Row(
                children: [
                  Expanded(child: _metricBox('Jarak Tempuh', '${state.distanceKm} km', Icons.route_outlined, AppColors.cardBlue)),
                  const SizedBox(width: 10),
                  Expanded(child: _metricBox('Kalori Terbakar', '${state.caloriesBurned} kkal', Icons.local_fire_department_rounded, AppColors.cardPink)),
                  const SizedBox(width: 10),
                  Expanded(child: _metricBox('Waktu Aktif', '${state.activeMinutes} mnt', Icons.timer_outlined, AppColors.cardIndigo)),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Grafik Langkah per Jam (Hourly Step Distribution)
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
                        Text('Distribusi Langkah per Jam',
                            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('Hari Ini', style: GoogleFonts.quicksand(fontSize: 12, color: AppColors.textSecondaryLight)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 110,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(state.hourlySteps.length, (i) {
                          final count = state.hourlySteps[i];
                          final barH = (count / 1500.0 * 75).clamp(10.0, 75.0);
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 22,
                                height: barH,
                                decoration: BoxDecoration(
                                  color: i == 3 ? AppColors.primary : AppColors.cardPeach,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(hours[i], style: GoogleFonts.quicksand(fontSize: 10, color: AppColors.textSecondaryLight)),
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Zona Latihan Klinis Diabetes (Cardio & Fat Burning)
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardMint,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: AppColors.success, size: 20),
                        const SizedBox(width: 8),
                        Text('Zona Latihan untuk Kontrol Gula',
                            style: GoogleFonts.quicksand(fontWeight: FontWeight.bold, fontSize: 14.5)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Zona Fat Burn (intensitas sedang, 50-70% detak jantung maksimal) paling efektif mengaktifkan reseptor GLUT-4 tanpa meningkatkan stres metabolik pada penderita pradiabetes.',
                      style: GoogleFonts.quicksand(fontSize: 12, height: 1.45, color: AppColors.textPrimaryLight),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryDark),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.quicksand(fontSize: 10.5, color: AppColors.textSecondaryLight)),
          Text(value, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
