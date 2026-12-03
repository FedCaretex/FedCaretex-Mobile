import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/api_config.dart';
import '../models/wearable_models.dart';

/// State utama fitur Open Wearables.
class OpenWearablesState {
  final List<WearableProviderItem> providers;
  final WearableSummary summary;
  final bool isSyncing;
  final bool isScanningBle;
  final String? statusMessage;
  final ClinicalAutoFillData? pendingAutoFill;

  const OpenWearablesState({
    required this.providers,
    required this.summary,
    this.isSyncing = false,
    this.isScanningBle = false,
    this.statusMessage,
    this.pendingAutoFill,
  });

  List<WearableProviderItem> get connectedProviders =>
      providers.where((p) => p.isConnected).toList(growable: false);

  OpenWearablesState copyWith({
    List<WearableProviderItem>? providers,
    WearableSummary? summary,
    bool? isSyncing,
    bool? isScanningBle,
    String? statusMessage,
    ClinicalAutoFillData? pendingAutoFill,
    bool clearPendingAutoFill = false,
  }) {
    return OpenWearablesState(
      providers: providers ?? this.providers,
      summary: summary ?? this.summary,
      isSyncing: isSyncing ?? this.isSyncing,
      isScanningBle: isScanningBle ?? this.isScanningBle,
      statusMessage: statusMessage ?? this.statusMessage,
      pendingAutoFill: clearPendingAutoFill
          ? null
          : (pendingAutoFill ?? this.pendingAutoFill),
    );
  }
}

class OpenWearablesNotifier extends StateNotifier<OpenWearablesState> {
  OpenWearablesNotifier() : super(_initialState()) {
    _restoreSavedConnections();
  }

  static const _kConnectedIdsKey = 'fedcaretex_ow_connected_ids_v1';

  static OpenWearablesState _initialState() {
    return OpenWearablesState(
      providers: const [
        WearableProviderItem(
          id: 'health_connect',
          name: 'Health Connect',
          platformHint: 'Android • Izin bawaan HP',
          mode: WearableConnectionMode.osPermission,
          isConnected: true,
          lastSyncLabel: 'Baru saja',
        ),
        WearableProviderItem(
          id: 'samsung_health',
          name: 'Samsung Health',
          platformHint: 'Android & Galaxy Watch',
          mode: WearableConnectionMode.osPermission,
        ),
        WearableProviderItem(
          id: 'apple_health',
          name: 'Apple Health',
          platformHint: 'iPhone & Apple Watch',
          mode: WearableConnectionMode.osPermission,
        ),
        WearableProviderItem(
          id: 'garmin',
          name: 'Garmin Connect',
          platformHint: 'Semua HP • Login akun',
          mode: WearableConnectionMode.cloudOAuth,
        ),
        WearableProviderItem(
          id: 'oura',
          name: 'Oura Ring',
          platformHint: 'Semua HP • Login akun',
          mode: WearableConnectionMode.cloudOAuth,
        ),
        WearableProviderItem(
          id: 'whoop',
          name: 'WHOOP',
          platformHint: 'Semua HP • Login akun',
          mode: WearableConnectionMode.cloudOAuth,
        ),
        WearableProviderItem(
          id: 'polar',
          name: 'Polar Flow',
          platformHint: 'Semua HP • Login akun',
          mode: WearableConnectionMode.cloudOAuth,
        ),
        WearableProviderItem(
          id: 'ble_cgm',
          name: 'Sensor Gula Darah (BLE)',
          platformHint: 'Glukometer / CGM Bluetooth',
          mode: WearableConnectionMode.bleScan,
        ),
      ],
      summary: WearableSummary(
        bloodGlucoseMgDl: 118,
        heartRateBpm: 72,
        sleepHours: 7.2,
        bmi: 24.4,
        stepsToday: 6840,
        spo2Pct: 98,
        hypertensionHint: false,
        glucose24hTrend: const [96, 102, 128, 118, 110, 124, 116, 118],
        sourceName: 'Health Connect (Mode Contoh)',
        syncedAt: DateTime.now(),
        isLiveFromServer: false,
      ),
    );
  }

  Future<void> _restoreSavedConnections() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_kConnectedIdsKey);
      if (saved == null || saved.isEmpty) return;

      final updated = state.providers
          .map((p) => p.copyWith(
                isConnected: saved.contains(p.id),
                lastSyncLabel: saved.contains(p.id) ? 'Tersimpan' : null,
              ))
          .toList(growable: false);

      state = state.copyWith(providers: updated);
    } catch (_) {
      // Abaikan kegagalan storage agar aplikasi tetap jalan.
    }
  }

  Future<void> _persistConnections(List<WearableProviderItem> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = list
          .where((p) => p.isConnected)
          .map((p) => p.id)
          .toList(growable: false);
      await prefs.setStringList(_kConnectedIdsKey, ids);
    } catch (_) {}
  }

  /// Hubungkan atau putuskan salah satu provider wearable.
  Future<void> toggleProvider(String providerId) async {
    final target = state.providers.firstWhere((p) => p.id == providerId);
    final nextConnected = !target.isConnected;

    if (nextConnected && target.mode == WearableConnectionMode.bleScan) {
      state = state.copyWith(
        isScanningBle: true,
        statusMessage: 'Memindai perangkat Bluetooth di sekitar...',
      );
      await Future<void>.delayed(const Duration(milliseconds: 900));
    }

    final updated = state.providers.map((p) {
      if (p.id != providerId) return p;
      return p.copyWith(
        isConnected: nextConnected,
        lastSyncLabel: nextConnected ? 'Baru saja' : null,
      );
    }).toList(growable: false);

    await _persistConnections(updated);

    final activeNames = updated
        .where((p) => p.isConnected)
        .map((p) => p.name)
        .join(', ');

    state = state.copyWith(
      providers: updated,
      isScanningBle: false,
      summary: WearableSummary(
        bloodGlucoseMgDl: state.summary.bloodGlucoseMgDl,
        heartRateBpm: state.summary.heartRateBpm,
        sleepHours: state.summary.sleepHours,
        bmi: state.summary.bmi,
        stepsToday: state.summary.stepsToday,
        spo2Pct: state.summary.spo2Pct,
        hypertensionHint: state.summary.hypertensionHint,
        glucose24hTrend: state.summary.glucose24hTrend,
        sourceName:
            activeNames.isEmpty ? 'Belum ada perangkat' : activeNames,
        syncedAt: DateTime.now(),
        isLiveFromServer: state.summary.isLiveFromServer,
      ),
      statusMessage: nextConnected
          ? '${target.name} berhasil dihubungkan.'
          : '${target.name} diputuskan.',
    );
  }

  /// Sinkronkan ringkasan terbaru dari server Open Wearables.
  /// Jika server belum aktif, jatuh dengan aman ke data contoh realistis.
  Future<void> syncNow({String userId = 'demo-user'}) async {
    state = state.copyWith(
      isSyncing: true,
      statusMessage: 'Menyinkronkan data dari Open Wearables...',
    );

    try {
      final uri = Uri.parse(ApiConfig.openWearablesSummaryUrl(userId));
      final resp =
          await http.get(uri).timeout(const Duration(seconds: 4));

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final glucose = _readDouble(decoded, 'blood_glucose_mg_dl', 118);
        final hr = _readDouble(decoded, 'heart_rate_bpm', 72).round();
        final sleep = _readDouble(decoded, 'sleep_hours', 7.2);
        final bmi = _readDouble(decoded, 'bmi', 24.4);
        final steps = _readDouble(decoded, 'steps', 6840).round();
        final spo2 = _readDouble(decoded, 'spo2_pct', 98).round();

        state = state.copyWith(
          isSyncing: false,
          summary: WearableSummary(
            bloodGlucoseMgDl: glucose,
            heartRateBpm: hr,
            sleepHours: sleep,
            bmi: bmi,
            stepsToday: steps,
            spo2Pct: spo2,
            hypertensionHint: decoded['hypertension_hint'] == true,
            glucose24hTrend: state.summary.glucose24hTrend,
            sourceName: 'Open Wearables (Live)',
            syncedAt: DateTime.now(),
            isLiveFromServer: true,
          ),
          statusMessage: 'Data terbaru berhasil disinkronkan dari server.',
        );
        return;
      }
    } catch (_) {
      // Server Open Wearables lokal belum berjalan -> fallback ke Mode Contoh.
    }

    final active = state.connectedProviders;
    final label = active.isEmpty
        ? 'Mode Contoh'
        : '${active.first.name} (Mode Contoh)';

    state = state.copyWith(
      isSyncing: false,
      summary: WearableSummary(
        bloodGlucoseMgDl: 116,
        heartRateBpm: 71,
        sleepHours: 7.4,
        bmi: 24.2,
        stepsToday: 7210,
        spo2Pct: 98,
        hypertensionHint: false,
        glucose24hTrend: const [94, 100, 126, 116, 108, 121, 114, 116],
        sourceName: label,
        syncedAt: DateTime.now(),
        isLiveFromServer: false,
      ),
      statusMessage:
          'Sinkronisasi selesai (Mode Contoh aktif karena server lokal belum berjalan).',
    );
  }

  /// Siapkan data klinis valid agar bisa dibaca otomatis oleh halaman Cek Kondisi.
  ClinicalAutoFillData prepareAutoFillForCheck() {
    final payload = state.summary.toClinicalAutoFill();
    state = state.copyWith(
      pendingAutoFill: payload,
      statusMessage: 'Data BMI & Gula Darah siap diisi otomatis ke Cek Kondisi.',
    );
    return payload;
  }

  void clearPendingAutoFill() {
    state = state.copyWith(clearPendingAutoFill: true);
  }

  double _readDouble(Map<String, dynamic> map, String key, double fallback) {
    final val = map[key];
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? fallback;
    return fallback;
  }
}

final wearablesProvider =
    StateNotifierProvider<OpenWearablesNotifier, OpenWearablesState>(
  (ref) => OpenWearablesNotifier(),
);
