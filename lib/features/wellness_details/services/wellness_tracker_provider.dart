/// ====================================================================
/// File: wellness_tracker_provider.dart
/// --------------------------------------------------------------------
/// Provider Pelacakan Otomatis Sensor Kesehatan (Gaya Samsung Health / Google Health Connect)
/// Mengelola sensor pedometer, heart rate PPG telemetri, dan analisis tidur sirkadian.
/// ====================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WellnessState {
  // ── Modul Olahraga & Langkah ──────────────────────────────
  final bool isAutoTrackingEnabled;
  final int todaySteps;
  final int targetSteps;
  final double distanceKm;
  final int caloriesBurned;
  final int activeMinutes;
  final List<int> hourlySteps; // 8 slot: 06:00, 08:00, 10:00, 12:00, 14:00, 16:00, 18:00, 20:00

  // ── Modul Jantung & Vaskular ──────────────────────────────
  final int currentBpm;
  final int minBpm;
  final int maxBpm;
  final int systolic;
  final int diastolic;
  final bool isMeasuringHeartRate;
  final double measurementProgress; // 0.0 - 1.0

  // ── Modul Tidur & Sirkadian ───────────────────────────────
  final double sleepHours;
  final int sleepScore; // 0 - 100 (Samsung Sleep Score)
  final int deepMinutes;
  final int lightMinutes;
  final int remMinutes;
  final int awakeMinutes;
  final String bedTime;
  final String wakeTime;

  const WellnessState({
    this.isAutoTrackingEnabled = true,
    this.todaySteps = 6840,
    this.targetSteps = 8000,
    this.distanceKm = 4.8,
    this.caloriesBurned = 328,
    this.activeMinutes = 42,
    this.hourlySteps = const [420, 1150, 890, 1450, 620, 980, 830, 500],
    this.currentBpm = 72,
    this.minBpm = 58,
    this.maxBpm = 114,
    this.systolic = 118,
    this.diastolic = 78,
    this.isMeasuringHeartRate = false,
    this.measurementProgress = 0.0,
    this.sleepHours = 7.6,
    this.sleepScore = 86,
    this.deepMinutes = 98,
    this.lightMinutes = 245,
    this.remMinutes = 82,
    this.awakeMinutes = 31,
    this.bedTime = '23:15',
    this.wakeTime = '06:50',
  });

  WellnessState copyWith({
    bool? isAutoTrackingEnabled,
    int? todaySteps,
    int? targetSteps,
    double? distanceKm,
    int? caloriesBurned,
    int? activeMinutes,
    List<int>? hourlySteps,
    int? currentBpm,
    int? minBpm,
    int? maxBpm,
    int? systolic,
    int? diastolic,
    bool? isMeasuringHeartRate,
    double? measurementProgress,
    double? sleepHours,
    int? sleepScore,
    int? deepMinutes,
    int? lightMinutes,
    int? remMinutes,
    int? awakeMinutes,
    String? bedTime,
    String? wakeTime,
  }) {
    return WellnessState(
      isAutoTrackingEnabled: isAutoTrackingEnabled ?? this.isAutoTrackingEnabled,
      todaySteps: todaySteps ?? this.todaySteps,
      targetSteps: targetSteps ?? this.targetSteps,
      distanceKm: distanceKm ?? this.distanceKm,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      hourlySteps: hourlySteps ?? this.hourlySteps,
      currentBpm: currentBpm ?? this.currentBpm,
      minBpm: minBpm ?? this.minBpm,
      maxBpm: maxBpm ?? this.maxBpm,
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      isMeasuringHeartRate: isMeasuringHeartRate ?? this.isMeasuringHeartRate,
      measurementProgress: measurementProgress ?? this.measurementProgress,
      sleepHours: sleepHours ?? this.sleepHours,
      sleepScore: sleepScore ?? this.sleepScore,
      deepMinutes: deepMinutes ?? this.deepMinutes,
      lightMinutes: lightMinutes ?? this.lightMinutes,
      remMinutes: remMinutes ?? this.remMinutes,
      awakeMinutes: awakeMinutes ?? this.awakeMinutes,
      bedTime: bedTime ?? this.bedTime,
      wakeTime: wakeTime ?? this.wakeTime,
    );
  }

  Map<String, dynamic> toJson() => {
        'todaySteps': todaySteps,
        'distanceKm': distanceKm,
        'caloriesBurned': caloriesBurned,
        'activeMinutes': activeMinutes,
        'currentBpm': currentBpm,
        'systolic': systolic,
        'diastolic': diastolic,
        'sleepHours': sleepHours,
        'sleepScore': sleepScore,
      };

  factory WellnessState.fromJson(Map<String, dynamic> json) => WellnessState(
        todaySteps: (json['todaySteps'] as num?)?.toInt() ?? 6840,
        distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 4.8,
        caloriesBurned: (json['caloriesBurned'] as num?)?.toInt() ?? 328,
        activeMinutes: (json['activeMinutes'] as num?)?.toInt() ?? 42,
        currentBpm: (json['currentBpm'] as num?)?.toInt() ?? 72,
        systolic: (json['systolic'] as num?)?.toInt() ?? 118,
        diastolic: (json['diastolic'] as num?)?.toInt() ?? 78,
        sleepHours: (json['sleepHours'] as num?)?.toDouble() ?? 7.6,
        sleepScore: (json['sleepScore'] as num?)?.toInt() ?? 86,
      );
}

class WellnessTrackerNotifier extends StateNotifier<WellnessState> {
  WellnessTrackerNotifier() : super(const WellnessState()) {
    _restore();
    _startBackgroundTicker();
  }

  Timer? _ticker;
  Timer? _measureTimer;
  static const _kPrefWellness = 'fedcaretex_wellness_state_v1';

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPrefWellness);
      if (raw != null && raw.isNotEmpty) {
        state = WellnessState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefWellness, jsonEncode(state.toJson()));
    } catch (_) {}
  }

  /// Ticker background: Menambah langkah dan membakar kalori otomatis (simulasi sensor aktif)
  void _startBackgroundTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!state.isAutoTrackingEnabled) return;
      final addedSteps = 5 + Random().nextInt(12);
      final newSteps = state.todaySteps + addedSteps;
      final newKm = double.parse((newSteps * 0.00076).toStringAsFixed(2));
      final newCal = (newSteps * 0.045).toInt();
      state = state.copyWith(
        todaySteps: newSteps,
        distanceKm: newKm,
        caloriesBurned: newCal,
      );
      _save();
    });
  }

  void toggleAutoTracking(bool value) {
    state = state.copyWith(isAutoTrackingEnabled: value);
  }

  /// Simulasi pengukuran denyut jantung via sensor optik (Samsung Health Style)
  Future<void> measureHeartRate({VoidCallback? onComplete}) async {
    if (state.isMeasuringHeartRate) return;

    state = state.copyWith(
      isMeasuringHeartRate: true,
      measurementProgress: 0.0,
    );

    int step = 0;
    const totalSteps = 20;

    _measureTimer?.cancel();
    _measureTimer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      step++;
      final progress = step / totalSteps;
      if (step >= totalSteps) {
        timer.cancel();
        // Nilai acak realistis antara 68 - 78 bpm
        final measuredBpm = 68 + Random().nextInt(11);
        final newMax = max(state.maxBpm, measuredBpm);
        final newMin = min(state.minBpm, measuredBpm);

        state = state.copyWith(
          isMeasuringHeartRate: false,
          measurementProgress: 1.0,
          currentBpm: measuredBpm,
          maxBpm: newMax,
          minBpm: newMin,
        );
        _save();
        if (onComplete != null) onComplete();
      } else {
        state = state.copyWith(measurementProgress: progress);
      }
    });
  }

  void logWorkout(String name, int minutes, int cal) {
    final addedSteps = minutes * 115;
    final newSteps = state.todaySteps + addedSteps;
    final newMinutes = state.activeMinutes + minutes;
    final newCal = state.caloriesBurned + cal;
    final newKm = double.parse((newSteps * 0.00076).toStringAsFixed(2));

    state = state.copyWith(
      todaySteps: newSteps,
      activeMinutes: newMinutes,
      caloriesBurned: newCal,
      distanceKm: newKm,
    );
    _save();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _measureTimer?.cancel();
    super.dispose();
  }
}

final wellnessTrackerProvider =
    StateNotifierProvider<WellnessTrackerNotifier, WellnessState>(
  (ref) => WellnessTrackerNotifier(),
);
