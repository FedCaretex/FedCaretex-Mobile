import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../models/prediction_models.dart';
import '../../auth/auth_provider.dart';
import '../../fl_engine/data.dart';
import '../../fl_sync/services/fl_sync_provider.dart';
import 'on_device_predictor.dart';

class PredictionState {
  final bool loading;
  final PredictionResult? result;
  final ClinicalInput? lastInput;
  final List<HistoryItem> history; // riwayat di server (/history/{user_id})
  final List<HistoryItem> localHistory; // hasil on-device (disimpan aman di SharedPreferences lokal)
  final String? error;
  final bool onDevice;

  const PredictionState({
    this.loading = false,
    this.result,
    this.lastInput,
    this.history = const [],
    this.localHistory = const [],
    this.error,
    this.onDevice = true,
  });

  /// Gabungan riwayat server + on-device, terbaru di atas.
  List<HistoryItem> get allHistory {
    final all = [...localHistory, ...history];
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  }

  PredictionState copyWith({
    bool? loading,
    PredictionResult? result,
    ClinicalInput? lastInput,
    List<HistoryItem>? history,
    List<HistoryItem>? localHistory,
    String? error,
    bool clearError = false,
    bool? onDevice,
  }) {
    return PredictionState(
      loading: loading ?? this.loading,
      result: result ?? this.result,
      lastInput: lastInput ?? this.lastInput,
      history: history ?? this.history,
      localHistory: localHistory ?? this.localHistory,
      error: clearError ? null : (error ?? this.error),
      onDevice: onDevice ?? this.onDevice,
    );
  }
}

class PredictionNotifier extends StateNotifier<PredictionState> {
  PredictionNotifier(this.ref) : super(const PredictionState()) {
    _restore();
  }

  final Ref ref;

  static const _kPrefLastResult = 'fedcaretex_last_result_v1';
  static const _kPrefLastInput = 'fedcaretex_last_input_v1';
  static const _kPrefLocalHistory = 'fedcaretex_local_history_v1';

  /// Memulihkan sesi skrining terakhir, data form pasien, dan riwayat lokal dari perangkat.
  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      PredictionResult? restoredResult;
      final rawResult = prefs.getString(_kPrefLastResult);
      if (rawResult != null && rawResult.isNotEmpty) {
        restoredResult = PredictionResult.fromJson(
          jsonDecode(rawResult) as Map<String, dynamic>,
        );
      }

      ClinicalInput? restoredInput;
      final rawInput = prefs.getString(_kPrefLastInput);
      if (rawInput != null && rawInput.isNotEmpty) {
        restoredInput = ClinicalInput.fromJson(
          jsonDecode(rawInput) as Map<String, dynamic>,
        );
      }

      List<HistoryItem> restoredHistory = [];
      final rawHistory = prefs.getStringList(_kPrefLocalHistory);
      if (rawHistory != null && rawHistory.isNotEmpty) {
        restoredHistory = rawHistory.map((s) {
          return HistoryItem.fromJson(jsonDecode(s) as Map<String, dynamic>);
        }).toList();
      }

      state = state.copyWith(
        result: restoredResult,
        lastInput: restoredInput,
        localHistory: restoredHistory,
      );
    } catch (_) {
      // Abaikan bila format prefs lama tidak cocok
    }
  }

  Future<void> _saveToLocal(PredictionResult result, ClinicalInput input) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefLastResult, jsonEncode(result.toJson()));
      await prefs.setString(_kPrefLastInput, jsonEncode(input.toJson()));
      
      final historyStrings = state.localHistory
          .take(30)
          .map((h) => jsonEncode(h.toJson()))
          .toList();
      await prefs.setStringList(_kPrefLocalHistory, historyStrings);
    } catch (_) {}
  }

  void setOnDevice(bool value) {
    state = state.copyWith(onDevice: value, clearError: true);
  }

  Future<void> predict(ClinicalInput input) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      if (state.onDevice) {
        // Unduh + verifikasi model global terbaru, hitung SEMUA di perangkat.
        final gm = await ref.read(flSyncServiceProvider).fetchVerifiedModel();
        final result = OnDevicePredictor.predict(gm, input);
        final now = DateTime.now();
        final item = HistoryItem(
          id: now.microsecondsSinceEpoch.toString(),
          category: result.category,
          riskScore: result.riskScore,
          topFeature: result.shapBreakdown.isNotEmpty
              ? result.shapBreakdown.first.label
              : 'Glukosa',
          timestamp: now,
        );
        final updatedLocalHistory = [item, ...state.localHistory];
        state = state.copyWith(
          loading: false,
          result: result,
          lastInput: input,
          localHistory: updatedLocalHistory,
        );
        await _saveToLocal(result, input);
      } else {
        final userId = ref.read(authProvider)?.userId ?? '';
        if (userId.isEmpty) {
          throw Exception('Silakan masuk terlebih dahulu untuk menggunakan mode server.');
        }
        final json = await apiClient.post('/predict', body: {
          ...input.toJson(),
          'user_id': userId,
        });
        final result = PredictionResult.fromJson(json);
        final now = DateTime.now();
        final item = HistoryItem(
          id: now.microsecondsSinceEpoch.toString(),
          category: result.category,
          riskScore: result.riskScore,
          topFeature: result.shapBreakdown.isNotEmpty
              ? result.shapBreakdown.first.label
              : 'Glukosa',
          timestamp: now,
        );
        final updatedLocalHistory = [item, ...state.localHistory];
        state = state.copyWith(
          loading: false,
          result: result,
          lastInput: input,
          localHistory: updatedLocalHistory,
        );
        await _saveToLocal(result, input);
        await loadHistory();
      }
    } catch (e) {
      state = state.copyWith(loading: false, error: describeFlError(e));
    }
  }

  Future<void> loadHistory() async {
    try {
      final userId = ref.read(authProvider)?.userId ?? '';
      if (userId.isEmpty) return;
      final json = await apiClient.get('/history/$userId');
      final items = (json as List)
          .map((e) => HistoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
      state = state.copyWith(history: items);
    } catch (_) {}
  }

  /// Simulasi "Bagaimana Jika" (What-If) untuk fitur klinis terpilih.
  /// Menggunakan endpoint `POST /predict/what-if` saat mode server, atau
  /// langsung menghitung di perangkat melalui `OnDevicePredictor` saat mode privat.
  Future<WhatIfResult?> simulateWhatIf({
    required ClinicalInput baseline,
    double? bmi,
    double? hba1c,
    double? bloodGlucose,
  }) async {
    final simulatedInput = ClinicalInput(
      gender: baseline.gender,
      age: baseline.age,
      hypertension: baseline.hypertension,
      heartDisease: baseline.heartDisease,
      smokingHistory: baseline.smokingHistory,
      bmi: bmi ?? baseline.bmi,
      hba1c: hba1c ?? baseline.hba1c,
      bloodGlucose: bloodGlucose ?? baseline.bloodGlucose,
    );

    if (!state.onDevice) {
      try {
        final overrides = <String, dynamic>{
          if (bmi != null) 'bmi': bmi,
          if (hba1c != null) 'HbA1c_level': hba1c,
          if (bloodGlucose != null) 'blood_glucose_level': bloodGlucose,
        };
        final json = await apiClient.post('/predict/what-if', body: {
          'baseline': baseline.toJson(),
          'overrides': overrides,
        });
        return WhatIfResult.fromJson(json);
      } catch (_) {
        // Fallback otomatis ke perhitungan on-device agar simulasi tetap responsif.
      }
    }

    try {
      final gm = await ref.read(flSyncServiceProvider).fetchVerifiedModel();
      final baseRes = state.result ?? OnDevicePredictor.predict(gm, baseline);
      final simRes = OnDevicePredictor.predict(gm, simulatedInput);
      return WhatIfResult(
        baselineScore: baseRes.riskScore,
        baselineCategory: baseRes.category,
        simulatedScore: simRes.riskScore,
        simulatedCategory: simRes.category,
        deltaScore: simRes.riskScore - baseRes.riskScore,
        source: 'device',
      );
    } catch (_) {
      return null;
    }
  }
}

final predictionProvider =
    StateNotifierProvider<PredictionNotifier, PredictionState>(
  (ref) => PredictionNotifier(ref),
);
