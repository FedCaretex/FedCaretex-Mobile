import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import '../main_screen.dart';
import 'models/wearable_models.dart';
import 'services/open_wearables_service.dart';

/// Halaman Alat Kesehatan (Open Wearables) dengan gaya FedCaretex v5
/// (Pastel Glass × Obsidian).
class WearablesScreen extends ConsumerWidget {
  const WearablesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wearablesProvider);
    final notifier = ref.read(wearablesProvider.notifier);
    final summary = state.summary;
    final connected = state.connectedProviders;

    return PastelMeshScaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.obsidian,
          onRefresh: () => notifier.syncNow(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
            children: [
              // ── Header Editorial ─────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alat Kesehatan',
                          style: AppTypography.pageTitleLight(),
                        ),
                        Text(
                          'Open Wearables',
                          style: AppTypography.pageTitleBoldItalic(),
                        ),
                      ],
                    ),
                  ),
                  AppCircleIconButton(
                    icon: AppIcons.refresh,
                    tooltip: 'Sinkronkan sekarang',
                    onPressed: state.isSyncing ? null : () => notifier.syncNow(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ── Obsidian Sync Hero ───────────────────────
              ObsidianHeroCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            AppIcons.watch,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                connected.isEmpty
                                    ? 'Belum ada alat terhubung'
                                    : '${connected.length} perangkat aktif',
                                style: AppTypography.cardTitle(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                summary.sourceName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.label(
                                  color: AppColors.textOnDarkMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppStatusBadge.done(
                          label: summary.isLiveFromServer ? 'Live' : 'Siap',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Data BMI dan gula darah dari jam tangan atau HP Anda dapat langsung mengisi form Cek Kondisi secara otomatis.',
                      style: AppTypography.body(
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppIridescentButton(
                            label: 'Isi ke Cek Kondisi',
                            leadingIcon: AppIcons.sparkles,
                            height: 46,
                            onPressed: () {
                              notifier.prepareAutoFillForCheck();
                              ref
                                  .read(bottomNavIndexProvider.notifier)
                                  .setIndex(1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Data BMI & Gula Darah disiapkan untuk Cek Kondisi.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        AppCircleIconButton(
                          icon: AppIcons.sliders,
                          tooltip: 'Kelola perangkat',
                          onPressed: () => _openProviderSheet(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (state.statusMessage != null) ...[
                const SizedBox(height: 12),
                GlassCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  borderRadius: 16,
                  child: Row(
                    children: [
                      const Icon(
                        AppIcons.shieldCheck,
                        size: 16,
                        color: AppColors.obsidian,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.statusMessage!,
                          style: AppTypography.label(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 18),

              // ── 2×2 Glass Bento Ringkasan Harian ─────────
              Text(
                'Ringkasan Hari Ini',
                style: AppTypography.cardTitle(),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricBentoCard(
                      icon: AppIcons.droplet,
                      title: 'Gula Darah',
                      value: summary.bloodGlucoseMgDl > 0
                          ? summary.bloodGlucoseMgDl.toStringAsFixed(0)
                          : '—',
                      unit: 'mg/dL',
                      badge: summary.bloodGlucoseMgDl > 0
                          ? const AppStatusBadge.autoFill()
                          : null,
                      subtitle: summary.bloodGlucoseMgDl > 0
                          ? null
                          : 'Menunggu sinkronisasi',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricBentoCard(
                      icon: AppIcons.scale,
                      title: 'Indeks BMI',
                      value: summary.bmi > 0
                          ? summary.bmi.toStringAsFixed(1)
                          : '—',
                      unit: 'kg/m²',
                      badge: summary.bmi > 0
                          ? const AppStatusBadge.autoFill()
                          : null,
                      subtitle:
                          summary.bmi > 0 ? null : 'Menunggu sinkronisasi',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricBentoCard(
                      icon: AppIcons.heartPulse,
                      title: 'Detak Jantung',
                      value: summary.heartRateBpm > 0
                          ? '${summary.heartRateBpm}'
                          : '—',
                      unit: 'bpm',
                      subtitle: 'Konteks harian',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricBentoCard(
                      icon: AppIcons.moon,
                      title: 'Tidur Semalam',
                      value: summary.sleepHours > 0
                          ? summary.sleepHours.toStringAsFixed(1)
                          : '—',
                      unit: 'jam',
                      subtitle: summary.stepsToday > 0
                          ? '${summary.stepsToday} langkah'
                          : 'Belum ada data',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // ── Pola Gula Darah 24 Jam ───────────────────
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Pola Gula Darah 24 Jam',
                            style: AppTypography.cardTitle(),
                          ),
                        ),
                        Text(
                          'Normal 80–140',
                          style: AppTypography.label(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (summary.glucose24hTrend.isEmpty)
                      Text(
                        'Belum ada riwayat gula darah 24 jam. Hubungkan perangkat atau sinkronkan server Open Wearables.',
                        style: AppTypography.body(),
                      )
                    else
                      SizedBox(
                        height: 92,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(
                            summary.glucose24hTrend.length,
                            (i) {
                              final val = summary.glucose24hTrend[i];
                              final ratio = ((val - 70) / 110).clamp(0.18, 1.0);
                              final isLast =
                                  i == summary.glucose24hTrend.length - 1;
                              return Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        val.toStringAsFixed(0),
                                        style: AppTypography.microBadge(
                                          color: isLast
                                              ? AppColors.obsidian
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Flexible(
                                        child: FractionallySizedBox(
                                          heightFactor: ratio,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: isLast
                                                  ? AppColors.obsidian
                                                  : null,
                                              gradient: isLast
                                                  ? null
                                                  : AppColors.iridescentGradient,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ── Daftar Koneksi Perangkat ─────────────────
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sumber Data & Perangkat',
                      style: AppTypography.cardTitle(),
                    ),
                  ),
                  Text(
                    'Izin HP / Akun / BLE',
                    style: AppTypography.label(color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...state.providers.take(4).map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ProviderRowCard(
                        item: p,
                        onToggle: () => notifier.toggleProvider(p.id),
                      ),
                    ),
                  ),
              const SizedBox(height: 4),
              AppSecondaryButton(
                label: 'Lihat Semua Perangkat (${state.providers.length})',
                leadingIcon: AppIcons.bluetooth,
                onPressed: () => _openProviderSheet(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openProviderSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(wearablesProvider);
            final notifier = ref.read(wearablesProvider.notifier);

            return Container(
              height: MediaQuery.sizeOf(context).height * 0.78,
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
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
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hubungkan Perangkat',
                              style: AppTypography.cardTitle()
                                  .copyWith(fontSize: 17),
                            ),
                            Text(
                              'Pilih sumber data HP, akun jam tangan, atau sensor BLE',
                              style: AppTypography.label(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppCircleIconButton(
                        icon: AppIcons.close,
                        size: 36,
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      itemCount: state.providers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final item = state.providers[index];
                        return _ProviderRowCard(
                          item: item,
                          onToggle: () => notifier.toggleProvider(item.id),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppPrimaryButton(
                    label: state.isSyncing
                        ? 'Menyinkronkan...'
                        : 'Sinkronkan Sekarang',
                    isLoading: state.isSyncing,
                    onPressed: () async {
                      await notifier.syncNow();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MetricBentoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String unit;
  final Widget? badge;
  final String? subtitle;

  const _MetricBentoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.unit,
    this.badge,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.obsidian),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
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
              Text(value, style: AppTypography.kpiHero().copyWith(fontSize: 26)),
              const SizedBox(width: 4),
              Text(unit, style: AppTypography.label(color: AppColors.textMuted)),
            ],
          ),
          const SizedBox(height: 8),
          if (badge != null)
            badge!
          else if (subtitle != null)
            Text(
              subtitle!,
              style: AppTypography.microBadge(color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }
}

class _ProviderRowCard extends StatelessWidget {
  final WearableProviderItem item;
  final VoidCallback onToggle;

  const _ProviderRowCard({
    required this.item,
    required this.onToggle,
  });

  IconData get _modeIcon {
    switch (item.mode) {
      case WearableConnectionMode.osPermission:
        return AppIcons.smartphone;
      case WearableConnectionMode.cloudOAuth:
        return AppIcons.cloudSync;
      case WearableConnectionMode.bleScan:
        return AppIcons.bluetooth;
      case WearableConnectionMode.demoMock:
        return AppIcons.watch;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 20,
      onTap: onToggle,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: item.isConnected ? AppColors.obsidian : AppColors.canvas,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Icon(
              _modeIcon,
              size: 18,
              color: item.isConnected ? Colors.white : AppColors.obsidian,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.cardTitle(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    AppStatusBadge.deviceMode(item.mode.badgeLabel),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.platformHint,
                  style: AppTypography.label(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppToggleSwitch(
            value: item.isConnected,
            onChanged: (_) => onToggle(),
          ),
        ],
      ),
    );
  }
}
