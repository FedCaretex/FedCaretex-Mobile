import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import '../../models/prediction_models.dart';
import '../fl_engine/data.dart';
import '../wearables/services/open_wearables_service.dart';
import 'services/nutrition_advisor.dart';
import 'services/prediction_provider.dart';

/// Layar Cek Kondisi Risiko Diabetes, Penjelasan 8 Faktor (SHAP),
/// dan Simulasi "Bagaimana Jika" (What-If) — FedCaretex v5.
class PredictionScreen extends ConsumerStatefulWidget {
  const PredictionScreen({super.key});

  @override
  ConsumerState<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends ConsumerState<PredictionScreen> {
  final _ageCtrl = TextEditingController(text: '45');
  final _bmiCtrl = TextEditingController(text: '25.0');
  final _hba1cCtrl = TextEditingController(text: '5.5');
  final _glucoseCtrl = TextEditingController(text: '100');

  String _gender = 'Female';
  String _smoking = 'never';
  bool _hypertension = false;
  bool _heartDisease = false;
  bool _initializedFromState = false;

  // State simulasi What-If
  double? _simBmi;
  double? _simHba1c;
  double? _simGlucose;
  WhatIfResult? _whatIfResult;
  bool _simLoading = false;

  static const _smokingOptions = <AppDropdownOption<String>>[
    AppDropdownOption(
      value: 'never',
      label: 'Tidak pernah merokok',
      subtitle: 'Belum pernah merokok secara rutin',
    ),
    AppDropdownOption(
      value: 'former',
      label: 'Mantan perokok',
      subtitle: 'Pernah merokok, kini sudah berhenti',
    ),
    AppDropdownOption(
      value: 'not current',
      label: 'Tidak merokok saat ini',
      subtitle: 'Sudah berhenti dalam waktu dekat',
    ),
    AppDropdownOption(
      value: 'current',
      label: 'Perokok aktif',
      subtitle: 'Masih merokok saat ini',
    ),
    AppDropdownOption(
      value: 'ever',
      label: 'Pernah sesekali',
      subtitle: 'Pernah merokok di masa lalu',
    ),
    AppDropdownOption(
      value: 'No Info',
      label: 'Tidak ingin menyebutkan',
      subtitle: 'Gunakan nilai netral sistem',
    ),
  ];

  @override
  void dispose() {
    _ageCtrl.dispose();
    _bmiCtrl.dispose();
    _hba1cCtrl.dispose();
    _glucoseCtrl.dispose();
    super.dispose();
  }

  void _applyInput(ClinicalInput i) {
    _ageCtrl.text = i.age.toStringAsFixed(0);
    _bmiCtrl.text = i.bmi.toStringAsFixed(1);
    _hba1cCtrl.text = i.hba1c.toStringAsFixed(1);
    _glucoseCtrl.text = i.bloodGlucose.toStringAsFixed(0);
    _gender = i.gender;
    _smoking = i.smokingHistory;
    _hypertension = i.hypertension == 1;
    _heartDisease = i.heartDisease == 1;
    _simBmi = i.bmi;
    _simHba1c = i.hba1c;
    _simGlucose = i.bloodGlucose;
  }

  double? _parseNum(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final errs = <String>[];
    double? read(TextEditingController c, String label, double lo, double hi) {
      final v = _parseNum(c);
      if (v == null || v < lo || v > hi) {
        errs.add('$label (${lo.toInt()}–${hi.toInt()})');
        return null;
      }
      return v;
    }

    final age = read(_ageCtrl, 'Usia', 1, 120);
    final bmi = read(_bmiCtrl, 'BMI', 10, 100);
    final hba1c = read(_hba1cCtrl, 'HbA1c', 3, 20);
    final glucose = read(_glucoseCtrl, 'Gula Darah', 40, 500);
    if (errs.isNotEmpty) {
      _toast('Periksa kembali: ${errs.join(', ')}');
      return;
    }

    final input = ClinicalInput(
      gender: _gender,
      age: age!,
      hypertension: _hypertension ? 1 : 0,
      heartDisease: _heartDisease ? 1 : 0,
      smokingHistory: _smoking,
      bmi: bmi!,
      hba1c: hba1c!,
      bloodGlucose: glucose!,
    );

    setState(() {
      _simBmi = bmi;
      _simHba1c = hba1c;
      _simGlucose = glucose;
      _whatIfResult = null;
    });

    await ref.read(predictionProvider.notifier).predict(input);
  }

  Future<void> _runWhatIf(ClinicalInput baseline) async {
    setState(() => _simLoading = true);
    final res = await ref.read(predictionProvider.notifier).simulateWhatIf(
          baseline: baseline,
          bmi: _simBmi ?? baseline.bmi,
          hba1c: _simHba1c ?? baseline.hba1c,
          bloodGlucose: _simGlucose ?? baseline.bloodGlucose,
        );
    if (!mounted) return;
    setState(() {
      _simLoading = false;
      _whatIfResult = res;
    });
  }

  void _applyWearableAutoFill() {
    final summary = ref.read(wearablesProvider).summary;
    if (summary.bmi <= 0 && summary.bloodGlucoseMgDl <= 0) {
      _toast('Belum ada data dari Alat Kesehatan. Sinkronkan perangkat terlebih dahulu.');
      ref.read(wearablesProvider.notifier).clearPendingAutoFill();
      return;
    }
    setState(() {
      if (summary.bmi > 0) _bmiCtrl.text = summary.bmi.toStringAsFixed(1);
      if (summary.bloodGlucoseMgDl > 0) {
        _glucoseCtrl.text = summary.bloodGlucoseMgDl.toStringAsFixed(0);
      }
      _hypertension = summary.hypertensionHint;
    });
    ref.read(wearablesProvider.notifier).clearPendingAutoFill();
    _toast('BMI & Gula Darah diisi otomatis dari ${summary.sourceName}.');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(predictionProvider);
    final wearableState = ref.watch(wearablesProvider);

    if (!_initializedFromState && state.lastInput != null) {
      _applyInput(state.lastInput!);
      _initializedFromState = true;
    }

    // Jika ada data Auto-Fill tertunda dari halaman Alat Kesehatan, terapkan otomatis.
    if (wearableState.pendingAutoFill != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyWearableAutoFill();
      });
    }

    final result = state.result;
    final baseline = state.lastInput;

    return PastelMeshScaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            // ── Header Editorial ─────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cek Kondisi', style: AppTypography.pageTitleLight()),
                      Text(
                        'Risiko Diabetes',
                        style: AppTypography.pageTitleBoldItalic(),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.refresh,
                  tooltip: 'Reset formulir',
                  onPressed: () {
                    setState(() {
                      _ageCtrl.text = '45';
                      _bmiCtrl.text = '25.0';
                      _hba1cCtrl.text = '5.5';
                      _glucoseCtrl.text = '100';
                      _gender = 'Female';
                      _smoking = 'never';
                      _hypertension = false;
                      _heartDisease = false;
                      _whatIfResult = null;
                    });
                    _toast('Formulir dikembalikan ke nilai awal.');
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Banner Auto-Fill Open Wearables ──────────────
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 20,
              onTap: _applyWearableAutoFill,
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.obsidian,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.watch,
                      size: 17,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Isi otomatis dari Alat Kesehatan',
                          style: AppTypography.cardTitle(),
                        ),
                        Text(
                          'BMI ${wearableState.summary.bmi.toStringAsFixed(1)} • Gula ${wearableState.summary.bloodGlucoseMgDl.toStringAsFixed(0)} mg/dL',
                          style: AppTypography.label(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const AppStatusBadge.autoFill(),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ── Mode Proses (Di Perangkat vs Server) ─────────
            AppSegmentedSwitch(
              labels: const ['Di Perangkat (Privat)', 'Via Server'],
              selectedIndex: state.onDevice ? 0 : 1,
              onChanged: (i) =>
                  ref.read(predictionProvider.notifier).setOnDevice(i == 0),
            ),
            const SizedBox(height: 14),

            // ── Form 8 Fitur Klinis Resmi ────────────────────
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Data Klinis Anda', style: AppTypography.sectionTitle()),
                  const SizedBox(height: 4),
                  Text(
                    'Menggunakan 8 indikator klinis resmi untuk skrining risiko diabetes.',
                    style: AppTypography.label(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),

                  // 1. Jenis Kelamin
                  Text(
                    'Jenis Kelamin',
                    style: AppTypography.label(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  AppSegmentedSwitch(
                    labels: const ['Perempuan', 'Laki-laki'],
                    selectedIndex: _gender == 'Male' ? 1 : 0,
                    onChanged: (i) =>
                        setState(() => _gender = i == 1 ? 'Male' : 'Female'),
                  ),
                  const SizedBox(height: 14),

                  // 2 & 3. Usia + BMI
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _ageCtrl,
                          label: 'Usia',
                          suffixText: 'th',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: _bmiCtrl,
                          label: 'Indeks BMI',
                          suffixText: 'kg/m²',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 4 & 5. HbA1c + Gula Darah
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _hba1cCtrl,
                          label: 'Kadar HbA1c',
                          suffixText: '%',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: _glucoseCtrl,
                          label: 'Gula Darah',
                          suffixText: 'mg/dL',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 6. Riwayat Merokok (Frosted Dropdown Sheet)
                  AppDropdownField<String>(
                    label: 'Riwayat Merokok',
                    sheetTitle: 'Pilih Riwayat Merokok',
                    sheetSubtitle:
                        'Digunakan sebagai salah satu faktor risiko metabolik',
                    value: _smoking,
                    options: _smokingOptions,
                    onChanged: (v) => setState(() => _smoking = v),
                  ),
                  const SizedBox(height: 14),

                  // 7 & 8. Hipertensi & Riwayat Jantung
                  _ClinicalToggleRow(
                    title: 'Riwayat Hipertensi',
                    subtitle: 'Tekanan darah tinggi terdiagnosis',
                    value: _hypertension,
                    onChanged: (v) => setState(() => _hypertension = v),
                  ),
                  const Divider(height: 20, color: AppColors.borderSubtle),
                  _ClinicalToggleRow(
                    title: 'Riwayat Penyakit Jantung',
                    subtitle: 'Pernah mengalami gangguan kardiovaskular',
                    value: _heartDisease,
                    onChanged: (v) => setState(() => _heartDisease = v),
                  ),

                  if (state.error != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.dangerBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        state.error!,
                        style: AppTypography.label(color: AppColors.danger),
                      ),
                    ),
                  ],

                  const SizedBox(height: 18),
                  AppPrimaryButton(
                    label: state.loading
                        ? 'Menganalisis Kondisi...'
                        : 'Mulai Cek Kondisi',
                    leadingIcon: AppIcons.sparkles,
                    isLoading: state.loading,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),

            // ── Hasil Skrining, SHAP, Nutrisi & What-If Simulator ──
            if (result != null) ...[
              const SizedBox(height: 18),
              _RiskResultSection(result: result),
              const SizedBox(height: 14),
              _ShapBreakdownSection(items: result.shapBreakdown),
              if (result.recommendations.isNotEmpty) ...[
                const SizedBox(height: 14),
                _RecommendationsSection(items: result.recommendations),
              ],
              const SizedBox(height: 14),
              _NutritionPlanCard(plan: NutritionAdvisor.build(result)),
              if (baseline != null) ...[
                const SizedBox(height: 14),
                _WhatIfSimulatorCard(
                  baseline: baseline,
                  bmi: _simBmi ?? baseline.bmi,
                  hba1c: _simHba1c ?? baseline.hba1c,
                  glucose: _simGlucose ?? baseline.bloodGlucose,
                  loading: _simLoading,
                  whatIfResult: _whatIfResult,
                  onBmiChanged: (v) => setState(() => _simBmi = v),
                  onHba1cChanged: (v) => setState(() => _simHba1c = v),
                  onGlucoseChanged: (v) => setState(() => _simGlucose = v),
                  onRun: () => _runWhatIf(baseline),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ClinicalToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ClinicalToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.cardTitle()),
              Text(
                subtitle,
                style: AppTypography.label(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        AppToggleSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _RiskResultSection extends StatelessWidget {
  final PredictionResult result;

  const _RiskResultSection({required this.result});

  @override
  Widget build(BuildContext context) {
    return ObsidianHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Hasil Skrining',
                style: AppTypography.label(color: AppColors.textOnDarkMuted),
              ),
              const Spacer(),
              AppStatusBadge.risk(result.category),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                result.riskScore.toStringAsFixed(1),
                style: AppTypography.kpiHero(color: Colors.white),
              ),
              const SizedBox(width: 6),
              Text(
                '/ 100',
                style: AppTypography.label(color: AppColors.textOnDarkMuted),
              ),
              const Spacer(),
              Text(
                result.source == 'device'
                    ? 'Diproses di Perangkat'
                    : 'Diproses di Server',
                style: AppTypography.microBadge(
                  color: AppColors.textOnDarkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            result.message,
            style: AppTypography.body(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Catatan: Hasil ini merupakan skrining awal edukatif dan bukan diagnosis medis resmi.',
            style: AppTypography.microBadge(color: AppColors.textOnDarkMuted),
          ),
        ],
      ),
    );
  }
}

class _ShapBreakdownSection extends StatelessWidget {
  final List<ShapItem> items;

  const _ShapBreakdownSection({required this.items});

  @override
  Widget build(BuildContext context) {
    final sorted = [...items]
      ..sort((a, b) => b.contribution.abs().compareTo(a.contribution.abs()));
    final maxAbs = sorted.isEmpty
        ? 1.0
        : sorted.first.contribution.abs().clamp(0.05, 10.0);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Faktor Pendorong Risiko (8 Indikator)',
            style: AppTypography.sectionTitle(),
          ),
          const SizedBox(height: 4),
          Text(
            'Menunjukkan kontribusi setiap indikator terhadap skor risiko Anda.',
            style: AppTypography.label(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          ...sorted.map((item) {
            final isUp = item.contribution >= 0;
            final ratio = (item.contribution.abs() / maxAbs).clamp(0.08, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.label} (${item.value})',
                          style: AppTypography.cardTitle()
                              .copyWith(fontSize: 13.5),
                        ),
                      ),
                      Text(
                        '${isUp ? '+' : ''}${item.contribution.toStringAsFixed(2)}',
                        style: AppTypography.microBadge(
                          color: isUp ? AppColors.riskHigh : AppColors.riskLow,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 7,
                      backgroundColor: AppColors.borderSubtle,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isUp ? AppColors.obsidian : AppColors.riskLow,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RecommendationsSection extends StatelessWidget {
  final List<String> items;

  const _RecommendationsSection({required this.items});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saran Langkah Selanjutnya', style: AppTypography.sectionTitle()),
          const SizedBox(height: 10),
          ...items.map(
            (rec) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      AppIcons.check,
                      size: 16,
                      color: AppColors.obsidian,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(rec, style: AppTypography.body())),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhatIfSimulatorCard extends StatelessWidget {
  final ClinicalInput baseline;
  final double bmi;
  final double hba1c;
  final double glucose;
  final bool loading;
  final WhatIfResult? whatIfResult;
  final ValueChanged<double> onBmiChanged;
  final ValueChanged<double> onHba1cChanged;
  final ValueChanged<double> onGlucoseChanged;
  final VoidCallback onRun;

  const _WhatIfSimulatorCard({
    required this.baseline,
    required this.bmi,
    required this.hba1c,
    required this.glucose,
    required this.loading,
    required this.whatIfResult,
    required this.onBmiChanged,
    required this.onHba1cChanged,
    required this.onGlucoseChanged,
    required this.onRun,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.sliders, size: 18, color: AppColors.obsidian),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Simulasi "Bagaimana Jika"',
                  style: AppTypography.sectionTitle(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Geser target BMI, HbA1c, atau gula darah untuk melihat perkiraan perubahan skor risiko.',
            style: AppTypography.label(color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          _SliderRow(
            label: 'Target BMI',
            valueText: '${bmi.toStringAsFixed(1)} kg/m²',
            value: bmi.clamp(15, 45),
            min: 15,
            max: 45,
            onChanged: onBmiChanged,
          ),
          _SliderRow(
            label: 'Target HbA1c',
            valueText: '${hba1c.toStringAsFixed(1)} %',
            value: hba1c.clamp(4.0, 12.0),
            min: 4.0,
            max: 12.0,
            onChanged: onHba1cChanged,
          ),
          _SliderRow(
            label: 'Target Gula Darah',
            valueText: '${glucose.toStringAsFixed(0)} mg/dL',
            value: glucose.clamp(70, 300),
            min: 70,
            max: 300,
            onChanged: onGlucoseChanged,
          ),
          const SizedBox(height: 8),
          AppIridescentButton(
            label: loading ? 'Menghitung Simulasi...' : 'Hitung Perubahan Risiko',
            leadingIcon: AppIcons.sparkles,
            height: 46,
            onPressed: loading ? null : onRun,
          ),
          if (whatIfResult != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.obsidian,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Perkiraan Skor Baru',
                          style: AppTypography.label(
                            color: AppColors.textOnDarkMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${whatIfResult!.simulatedScore.toStringAsFixed(1)} (${whatIfResult!.simulatedCategory})',
                          style: AppTypography.kpiMedium(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: whatIfResult!.deltaScore <= 0
                          ? AppColors.riskLowBg
                          : AppColors.riskHighBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${whatIfResult!.deltaScore <= 0 ? '' : '+'}${whatIfResult!.deltaScore.toStringAsFixed(1)} poin',
                      style: AppTypography.microBadge(
                        color: whatIfResult!.deltaScore <= 0
                            ? AppColors.riskLow
                            : AppColors.riskHigh,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(label, style: AppTypography.label()),
            const Spacer(),
            Text(
              valueText,
              style: AppTypography.cardTitle().copyWith(fontSize: 13.5),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.obsidian,
            inactiveTrackColor: AppColors.borderSubtle,
            thumbColor: AppColors.obsidian,
            overlayColor: AppColors.obsidian.withValues(alpha: 0.12),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _NutritionPlanCard extends StatelessWidget {
  final NutritionPlan plan;

  const _NutritionPlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(AppIcons.heartPulse,
                  size: 18, color: AppColors.obsidian),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Rekomendasi Pola Makan (PERKENI)',
                  style: AppTypography.sectionTitle(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(plan.focusTitle, style: AppTypography.cardTitle()),
          const SizedBox(height: 4),
          Text(plan.summary, style: AppTypography.body()),
          const SizedBox(height: 12),
          ...plan.meals.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.slot,
                      style: AppTypography.microBadge(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(m.menu, style: AppTypography.cardTitle()),
                    const SizedBox(height: 2),
                    Text(
                      m.reason,
                      style: AppTypography.label(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Batasi / Hindari:',
            style: AppTypography.label(color: AppColors.riskHigh)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          ...plan.avoidList.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $item', style: AppTypography.label()),
            ),
          ),
        ],
      ),
    );
  }
}
