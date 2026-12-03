import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import '../prediction/services/prediction_provider.dart';

/// Layar Riwayat & Perkembangan Skrining Riil (tanpa data grafik dummy).
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} • $hh:$mm';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final predState = ref.watch(predictionProvider);
    final history = predState.allHistory;
    // Ambil maksimal 7 pemeriksaan terakhir secara kronologis (lama -> baru)
    final chartItems = history.take(7).toList().reversed.toList();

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
                      Text('Riwayat', style: AppTypography.pageTitleLight()),
                      Text(
                        '& Perkembangan',
                        style: AppTypography.pageTitleBoldItalic(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Grafik Tren Skor Risiko Nyata ─────────────────
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tren Skor Risiko (${chartItems.length} Cek Terakhir)',
                          style: AppTypography.sectionTitle(),
                        ),
                      ),
                      if (chartItems.isNotEmpty)
                        Text(
                          '${chartItems.last.riskScore.toStringAsFixed(0)}/100',
                          style: AppTypography.cardTitle(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (chartItems.isEmpty)
                    Text(
                      'Grafik perkembangan akan muncul otomatis setelah Anda melakukan pemeriksaan kondisi pertama.',
                      style: AppTypography.body(),
                    )
                  else
                    SizedBox(
                      height: 100,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(chartItems.length, (i) {
                          final score = chartItems[i].riskScore;
                          final ratio = (score / 100.0).clamp(0.16, 1.0);
                          final isLast = i == chartItems.length - 1;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    score.toStringAsFixed(0),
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
                        }),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // ── Daftar Riwayat Skrining ──────────────────────
            Text('Catatan Cek Kondisi', style: AppTypography.sectionTitle()),
            const SizedBox(height: 10),
            if (history.isEmpty)
              GlassCard(
                child: Text(
                  'Belum ada riwayat cek kondisi. Hasil cek pertama Anda akan tersimpan rapi di sini.',
                  style: AppTypography.body(),
                ),
              )
            else
              ...history.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    borderRadius: 20,
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.obsidian,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              item.riskScore.toStringAsFixed(0),
                              style: AppTypography.cardTitle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Faktor utama: ${item.topFeature}',
                                style: AppTypography.cardTitle(),
                              ),
                              Text(
                                _formatDate(item.timestamp),
                                style: AppTypography.label(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppStatusBadge.risk(item.category),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
