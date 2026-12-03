import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import 'services/fl_sync_provider.dart';

/// Layar Privasi & Pembaruan Model (Federated Learning di Perangkat).
/// Menggunakan bahasa Indonesia yang mudah dipahami pasien tanpa mengurangi
/// fungsionalitas inti Federated Learning + Differential Privacy skripsi.
class FlSyncScreen extends ConsumerStatefulWidget {
  const FlSyncScreen({super.key});

  @override
  ConsumerState<FlSyncScreen> createState() => _FlSyncScreenState();
}

class _FlSyncScreenState extends ConsumerState<FlSyncScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(flSyncProvider.notifier).refreshModel());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(flSyncProvider);
    final notifier = ref.read(flSyncProvider.notifier);
    final enough = state.records.length >= kMinLocalRecords;

    return PastelMeshScaffold(
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
                  AppCircleIconButton(
                    icon: AppIcons.arrowLeft,
                    size: 40,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Privasi', style: AppTypography.pageTitleLight()),
                      Text(
                        '& Pembaruan Model',
                        style: AppTypography.pageTitleBoldItalic(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Hero Card Status Sinkronisasi Privat ─────────
            ObsidianHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        AppIcons.shieldCheck,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pelatihan Privat di Perangkat',
                          style: AppTypography.cardTitle(color: Colors.white),
                        ),
                      ),
                      AppStatusBadge.done(
                        label: state.busy ? 'Memproses' : 'Aman',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.status.isNotEmpty
                        ? state.status
                        : 'Data medis Anda tidak pernah meninggalkan ponsel. Hanya pembaruan ringkasan yang dilindungi privasi yang dikirim untuk membantu meningkatkan akurasi bersama.',
                    style: AppTypography.body(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppIridescentButton(
                    label: state.busy
                        ? 'Menyinkronkan Model...'
                        : 'Latih & Perbarui Model',
                    leadingIcon: AppIcons.sparkles,
                    height: 46,
                    onPressed: enough && !state.busy ? notifier.runSync : null,
                  ),
                ],
              ),
            ),

            if (state.error != null) ...[
              const SizedBox(height: 12),
              GlassCard(
                backgroundColor: AppColors.dangerBg,
                borderColor: AppColors.danger.withValues(alpha: 0.25),
                child: Text(
                  state.error!,
                  style: AppTypography.label(color: AppColors.danger),
                ),
              ),
            ],
            const SizedBox(height: 14),

            // ── Kartu Catatan Lokal di Ponsel ────────────────
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Catatan Tersimpan di HP',
                          style: AppTypography.sectionTitle(),
                        ),
                      ),
                      AppStatusBadge.neutral(
                        '${state.records.length} / $kMinLocalRecords min',
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    enough
                        ? 'Jumlah catatan lokal sudah cukup untuk pelatihan privat di perangkat.'
                        : 'Butuh minimal $kMinLocalRecords catatan lokal sebelum memperbarui model.',
                    style: AppTypography.body(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppSecondaryButton(
                          label: 'Muat Data Contoh',
                          height: 44,
                          onPressed:
                              state.busy ? null : () => notifier.loadDemoData(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppDangerButton(
                          label: 'Hapus Lokal',
                          height: 44,
                          onPressed: state.busy ? null : notifier.clearData,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (state.report != null) ...[
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Pembaruan Terakhir',
                      style: AppTypography.sectionTitle(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Versi Model: v${state.report!.modelVersion} • Catatan dilatih: ${state.report!.numExamples}',
                      style: AppTypography.body(),
                    ),
                    const SizedBox(height: 12),
                    AppPrimaryButton(
                      label: 'Gabungkan Pembaruan Global',
                      height: 46,
                      isLoading: state.busy,
                      onPressed: state.busy ? null : notifier.aggregateNow,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
