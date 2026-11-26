/// ====================================================================
/// File: prediction_screen.dart
/// --------------------------------------------------------------------
/// Layar Prediksi Risiko Pradiabetes & Explainable AI (SHAP)
/// Modular, bersih, dan memuat subkomponen yang terisolasi.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../models/prediction_models.dart';
import '../../shared/widgets/fade_in.dart';
import '../fl_engine/data.dart';
import '../fl_sync/services/fl_sync_provider.dart';
import 'components/history_tile.dart';
import 'components/input_clinical_card.dart';
import 'components/recommendation_card.dart';
import 'components/risk_result_card.dart';
import 'components/shap_bar_chart.dart';
import 'services/prediction_provider.dart';

class PredictionScreen extends ConsumerStatefulWidget {
  const PredictionScreen({super.key});

  @override
  ConsumerState<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends ConsumerState<PredictionScreen> {
  final _c = {
    'age': TextEditingController(text: '45'),
    'bmi': TextEditingController(text: '25'),
    'hba1c': TextEditingController(text: '5.5'),
    'glucose': TextEditingController(text: '100'),
  };
  String _gender = 'Female';
  String _smoking = 'never';
  bool _hypertension = false;
  bool _heartDisease = false;
  bool _filling = false;
  bool _initializedFromState = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _applyInput(ClinicalInput i) {
    _c['age']!.text = i.age.toString();
    _c['bmi']!.text = i.bmi.toString();
    _c['hba1c']!.text = i.hba1c.toString();
    _c['glucose']!.text = i.bloodGlucose.toString();
    _gender = i.gender;
    _smoking = i.smokingHistory;
    _hypertension = i.hypertension == 1;
    _heartDisease = i.heartDisease == 1;
  }

  void _resetForm() {
    setState(() {
      _c['age']!.text = '45';
      _c['bmi']!.text = '25';
      _c['hba1c']!.text = '5.5';
      _c['glucose']!.text = '100';
      _gender = 'Female';
      _smoking = 'never';
      _hypertension = false;
      _heartDisease = false;
    });
    _toast('Formulir direset ke nilai default.');
  }

  double? _num(String key) =>
      double.tryParse(_c[key]!.text.trim().replaceAll(',', '.'));

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _submit() async {
    final errs = <String>[];
    double? read(String key, String label, double lo, double hi) {
      final v = _num(key);
      if (v == null || v < lo || v > hi) {
        errs.add('$label (${lo.toInt()}-${hi.toInt()})');
        return null;
      }
      return v;
    }

    final age = read('age', 'Usia', 0, 120);
    final bmi = read('bmi', 'BMI', 10, 100);
    final hba1c = read('hba1c', 'HbA1c', 3, 20);
    final glucose = read('glucose', 'Glukosa', 40, 500);
    if (errs.isNotEmpty) {
      _toast('Periksa isian: ${errs.join(', ')}');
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
    await ref.read(predictionProvider.notifier).predict(input);
  }

  Future<void> _fillDemo() async {
    setState(() => _filling = true);
    try {
      final rec = await ref.read(flSyncServiceProvider).fetchDemoRecord();
      final i = rec.input;
      if (!mounted) return;
      setState(() => _applyInput(i));
      _toast('Data contoh demo berhasil dimuat.');
    } catch (e) {
      if (mounted) _toast(describeFlError(e));
    } finally {
      if (mounted) setState(() => _filling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(predictionProvider);

    if (!_initializedFromState && state.lastInput != null) {
      _applyInput(state.lastInput!);
      _initializedFromState = true;
    }

    final result = state.result;
    final history = state.allHistory;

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
                        'Prediksi risiko',
                        style: GoogleFonts.quicksand(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Reset form',
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      onPressed: _resetForm,
                    ),
                  ],
                ),
              ),
              FadeInUp(
                delay: const Duration(milliseconds: 60),
                child: Text(
                  'Isi data kesehatanmu. Hasil dilengkapi penjelasan faktor SHAP, bukan hanya angka.',
                  style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.textSecondaryLight),
                ),
              ),
              const SizedBox(height: 20),
              FadeInUp(
                delay: const Duration(milliseconds: 100),
                child: InputClinicalCard(
                  controllers: _c,
                  gender: _gender,
                  smoking: _smoking,
                  hypertension: _hypertension,
                  heartDisease: _heartDisease,
                  onDevice: state.onDevice,
                  loading: state.loading,
                  filling: _filling,
                  onGender: (v) => setState(() => _gender = v),
                  onSmoking: (v) => setState(() => _smoking = v),
                  onHypertension: (v) => setState(() => _hypertension = v),
                  onHeartDisease: (v) => setState(() => _heartDisease = v),
                  onOnDevice: (v) => ref.read(predictionProvider.notifier).setOnDevice(v),
                  onFillDemo: _fillDemo,
                  onSubmit: _submit,
                ),
              ),
              if (state.error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.error!,
                          style: GoogleFonts.quicksand(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (result != null) ...[
                const SizedBox(height: 20),
                FadeScaleIn(child: RiskResultCard(result: result)),
                const SizedBox(height: 16),
                FadeInUp(
                  delay: const Duration(milliseconds: 120),
                  child: ShapBarChart(items: result.shapBreakdown),
                ),
                const SizedBox(height: 16),
                FadeInUp(
                  delay: const Duration(milliseconds: 180),
                  child: RecommendationCard(items: result.recommendations),
                ),
              ],
              if (history.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Riwayat skrining tersimpan',
                  style: GoogleFonts.quicksand(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                ...history.take(5).map((h) => HistoryTile(item: h)),
              ],
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
