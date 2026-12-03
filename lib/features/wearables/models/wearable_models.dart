/// Mode koneksi perangkat wearable sesuai arsitektur `open-wearables`.
enum WearableConnectionMode {
  /// Pop-up izin bawaan OS (Android Health Connect, Samsung Health, iOS HealthKit).
  osPermission,

  /// Login akun pabrikan melalui Open Wearables Cloud OAuth (Garmin, Oura, Whoop, Polar).
  cloudOAuth,

  /// Pemindaian Bluetooth LE langsung (Glukometer / CGM / Tensimeter).
  bleScan,

  /// Data contoh lokal saat server Open Wearables belum aktif.
  demoMock,
}

extension WearableConnectionModeX on WearableConnectionMode {
  String get badgeLabel {
    switch (this) {
      case WearableConnectionMode.osPermission:
        return 'Izin HP';
      case WearableConnectionMode.cloudOAuth:
        return 'Login Akun';
      case WearableConnectionMode.bleScan:
        return 'Scan BLE';
      case WearableConnectionMode.demoMock:
        return 'Mode Contoh';
    }
  }

  String get shortGuide {
    switch (this) {
      case WearableConnectionMode.osPermission:
        return 'Tanpa scan — cukup beri izin baca data kesehatan di HP Anda.';
      case WearableConnectionMode.cloudOAuth:
        return 'Masuk akun perangkat melalui jalur aman Open Wearables.';
      case WearableConnectionMode.bleScan:
        return 'Pindai perangkat Bluetooth di sekitar Anda.';
      case WearableConnectionMode.demoMock:
        return 'Menggunakan data contoh realistis untuk simulasi offline.';
    }
  }
}

/// Informasi satu provider wearable yang didukung Open Wearables.
class WearableProviderItem {
  final String id;
  final String name;
  final String platformHint;
  final WearableConnectionMode mode;
  final bool isConnected;
  final String? lastSyncLabel;

  const WearableProviderItem({
    required this.id,
    required this.name,
    required this.platformHint,
    required this.mode,
    this.isConnected = false,
    this.lastSyncLabel,
  });

  WearableProviderItem copyWith({
    bool? isConnected,
    String? lastSyncLabel,
  }) {
    return WearableProviderItem(
      id: id,
      name: name,
      platformHint: platformHint,
      mode: mode,
      isConnected: isConnected ?? this.isConnected,
      lastSyncLabel: lastSyncLabel ?? this.lastSyncLabel,
    );
  }
}

/// Ringkasan harian terpadu dari Open Wearables.
class WearableSummary {
  final double bloodGlucoseMgDl;
  final int heartRateBpm;
  final double sleepHours;
  final double bmi;
  final int stepsToday;
  final int spo2Pct;
  final bool hypertensionHint;
  final List<double> glucose24hTrend;
  final String sourceName;
  final DateTime syncedAt;
  final bool isLiveFromServer;

  const WearableSummary({
    required this.bloodGlucoseMgDl,
    required this.heartRateBpm,
    required this.sleepHours,
    required this.bmi,
    required this.stepsToday,
    required this.spo2Pct,
    required this.hypertensionHint,
    required this.glucose24hTrend,
    required this.sourceName,
    required this.syncedAt,
    required this.isLiveFromServer,
  });

  /// Pemetaan ketat ke fitur klinis valid model MLP 8-fitur FedCaretex.
  /// Detak jantung, tidur, dan langkah hanya digunakan sebagai konteks gaya hidup.
  ClinicalAutoFillData toClinicalAutoFill() {
    return ClinicalAutoFillData(
      bmi: bmi.clamp(10.0, 100.0),
      bloodGlucoseMgDl: bloodGlucoseMgDl.clamp(80.0, 300.0),
      hypertensionHint: hypertensionHint,
      sourceName: sourceName,
    );
  }
}

/// Data klinis yang boleh mengisi otomatis form Cek Kondisi (model 8-fitur).
class ClinicalAutoFillData {
  final double bmi;
  final double bloodGlucoseMgDl;
  final bool hypertensionHint;
  final String sourceName;

  const ClinicalAutoFillData({
    required this.bmi,
    required this.bloodGlucoseMgDl,
    required this.hypertensionHint,
    required this.sourceName,
  });
}
