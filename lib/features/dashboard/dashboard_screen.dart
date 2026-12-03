import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import '../main_screen.dart';
import '../medication/medication_screen.dart';
import '../notes/daily_todo_screen.dart';
import '../prediction/services/prediction_provider.dart';
import '../profile/services/profile_provider.dart';
import '../progress/progress_screen.dart';
import '../wearables/services/open_wearables_service.dart';

/// Beranda Utama FedCaretex v5 (Pastel Glass × Obsidian).
/// Menampilkan sapaan editorial, status risiko terakhir, ringkasan Open Wearables,
/// dan pengingat obat hari ini dalam bahasa sehari-hari yang ramah pasien.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _firstName(String fullName) {
    final parts = fullName.trim().split(' ');
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : 'Anda';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final predState = ref.watch(predictionProvider);
    final wearableState = ref.watch(wearablesProvider);
    final meds = ref.watch(medicationProvider);

    final lastResult = predState.result;
    final summary = wearableState.summary;
    final takenMeds = meds.where((m) => m.isTaken).length;
    final nextMed = meds.where((m) => !m.isTaken).isNotEmpty
        ? meds.where((m) => !m.isTaken).first
        : (meds.isNotEmpty ? meds.first : null);

    return PastelMeshScaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            // ── Header Editorial ─────────────────────────────
            FadeInUp(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, ${_firstName(profile.name)}',
                          style: AppTypography.pageTitleLight(),
                        ),
                        Text(
                          'Kondisi Hari Ini',
                          style: AppTypography.pageTitleBoldItalic(),
                        ),
                      ],
                    ),
                  ),
                  AppCircleIconButton(
                    icon: AppIcons.bell,
                    tooltip: 'Notifikasi',
                    showBadgeDot: meds.any((m) => !m.isTaken),
                    onPressed: () => _showNotificationsSheet(context, meds),
                  ),
                  const SizedBox(width: 8),
                  AppCircleIconButton(
                    icon: AppIcons.user,
                    tooltip: 'Profil',
                    dark: true,
                    onPressed: () =>
                        ref.read(bottomNavIndexProvider.notifier).setIndex(3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Pintasan Cepat (Chips) ───────────────────────
            FadeInUp(
              delay: const Duration(milliseconds: 60),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    AppFilterChip(
                      label: 'Cek Risiko',
                      icon: AppIcons.sparkles,
                      selected: true,
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(1),
                    ),
                    const SizedBox(width: 8),
                    AppFilterChip(
                      label: 'To-Do Harian',
                      icon: AppIcons.edit,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DailyTodoScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppFilterChip(
                      label: 'Jadwal Obat',
                      icon: AppIcons.pill,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MedicationScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppFilterChip(
                      label: 'Alat',
                      icon: AppIcons.watch,
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                    ),
                    const SizedBox(width: 8),
                    AppFilterChip(
                      label: 'Riwayat',
                      icon: AppIcons.history,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProgressScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Obsidian Risk Hero Card ──────────────────────
            FadeInUp(
              delay: const Duration(milliseconds: 110),
              child: ObsidianHeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Status Risiko Terakhir',
                          style: AppTypography.label(
                            color: AppColors.textOnDarkMuted,
                          ),
                        ),
                        const Spacer(),
                        if (lastResult != null)
                          AppStatusBadge.risk(lastResult.category)
                        else
                          AppStatusBadge.neutral('Belum Cek'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          lastResult != null
                              ? lastResult.riskScore.toStringAsFixed(0)
                              : '—',
                          style: AppTypography.kpiHero(color: Colors.white),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          lastResult != null ? '/ 100' : 'skor risiko',
                          style: AppTypography.label(
                            color: AppColors.textOnDarkMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lastResult?.message ??
                          'Lakukan cek kondisi pertama untuk mengetahui tingkat risiko diabetes dan faktor pendorong utamanya.',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppIridescentButton(
                      label: lastResult == null
                          ? 'Mulai Cek Kondisi'
                          : 'Cek Ulang & Simulasi',
                      leadingIcon: AppIcons.sparkles,
                      height: 46,
                      onPressed: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(1),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // ── Ringkasan Open Wearables (2×2 Bento) ─────────
            FadeInUp(
              delay: const Duration(milliseconds: 160),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ringkasan Alat Hari Ini',
                      style: AppTypography.sectionTitle(),
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                    child: Text(
                      'Kelola Alat',
                      style: AppTypography.label(color: AppColors.obsidian)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Row(
                children: [
                  Expanded(
                    child: _DashboardMetricTile(
                      icon: AppIcons.droplet,
                      label: 'Gula Darah',
                      value: summary.bloodGlucoseMgDl > 0
                          ? summary.bloodGlucoseMgDl.toStringAsFixed(0)
                          : '—',
                      unit: 'mg/dL',
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardMetricTile(
                      icon: AppIcons.scale,
                      label: 'Indeks BMI',
                      value: summary.bmi > 0
                          ? summary.bmi.toStringAsFixed(1)
                          : '—',
                      unit: 'kg/m²',
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FadeInUp(
              delay: const Duration(milliseconds: 240),
              child: Row(
                children: [
                  Expanded(
                    child: _DashboardMetricTile(
                      icon: AppIcons.heartPulse,
                      label: 'Detak Jantung',
                      value: summary.heartRateBpm > 0
                          ? '${summary.heartRateBpm}'
                          : '—',
                      unit: 'bpm',
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DashboardMetricTile(
                      icon: AppIcons.moon,
                      label: 'Tidur Semalam',
                      value: summary.sleepHours > 0
                          ? summary.sleepHours.toStringAsFixed(1)
                          : '—',
                      unit: 'jam',
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Pengingat Obat Hari Ini ──────────────────────
            FadeInUp(
              delay: const Duration(milliseconds: 280),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pengingat Obat Hari Ini',
                      style: AppTypography.sectionTitle(),
                    ),
                  ),
                  Text(
                    '$takenMeds/${meds.length} selesai',
                    style: AppTypography.label(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            FadeInUp(
              delay: const Duration(milliseconds: 320),
              child: GlassCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MedicationScreen()),
                ),
                child: nextMed == null
                    ? Row(
                        children: [
                          const Icon(AppIcons.pill,
                              size: 20, color: AppColors.obsidian),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Belum ada jadwal obat. Ketuk untuk menambah.',
                              style: AppTypography.body(),
                            ),
                          ),
                          const Icon(AppIcons.chevronRight,
                              size: 18, color: AppColors.obsidian),
                        ],
                      )
                    : Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: nextMed.isTaken
                                  ? AppColors.obsidian
                                  : AppColors.canvas,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: Icon(
                              nextMed.isTaken ? AppIcons.check : AppIcons.pill,
                              size: 18,
                              color: nextMed.isTaken
                                  ? Colors.white
                                  : AppColors.obsidian,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(nextMed.name,
                                    style: AppTypography.cardTitle()),
                                const SizedBox(height: 2),
                                Text(
                                  '${nextMed.time} • ${nextMed.dose}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.label(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppCircleIconButton(
                            icon: nextMed.isTaken
                                ? AppIcons.check
                                : AppIcons.arrowRight,
                            size: 36,
                            dark: !nextMed.isTaken,
                            onPressed: () {
                              ref
                                  .read(medicationProvider.notifier)
                                  .toggle(nextMed.id);
                            },
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationsSheet(BuildContext context, List<MedItem> meds) {
    final pending = meds.where((m) => !m.isTaken).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.canvas,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Pengingat Hari Ini', style: AppTypography.sectionTitle()),
              const SizedBox(height: 12),
              if (pending.isEmpty)
                GlassCard(
                  child: Text(
                    'Semua jadwal obat hari ini sudah ditandai selesai.',
                    style: AppTypography.body(),
                  ),
                )
              else
                ...pending.take(3).map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          borderRadius: 18,
                          child: Row(
                            children: [
                              const Icon(AppIcons.pill,
                                  size: 18, color: AppColors.obsidian),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.name,
                                        style: AppTypography.cardTitle()),
                                    Text(
                                      '${m.time} • ${m.dose}',
                                      style: AppTypography.label(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 8),
              AppPrimaryButton(
                label: 'Tutup',
                height: 46,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final VoidCallback onTap;

  const _DashboardMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: AppColors.obsidian),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppTypography.kpiMedium()),
              const SizedBox(width: 4),
              Text(unit, style: AppTypography.label(color: AppColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }
}
