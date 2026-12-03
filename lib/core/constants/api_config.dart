import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Konfigurasi alamat server FedCaretex AI & Open Wearables.
///
/// Urutan prioritas:
/// 1. Override runtime tersimpan di SharedPreferences (bisa diubah dari menu Pengaturan Server).
/// 2. `--dart-define=API_BASE_URL=...` & `--dart-define=OPEN_WEARABLES_URL=...` saat build rilis.
/// 3. Default Wi-Fi lokal aktif (`192.168.1.4`) atau `127.0.0.1` untuk Web.
class ApiConfig {
  ApiConfig._();

  static const String defaultCloudUrl = 'https://nurillanwarr-fedcaretex-ai.hf.space';
  static const String defaultWifiHost = '192.168.1.4';
  static const String emulatorHost = '10.0.2.2';

  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: defaultCloudUrl,
  );

  /// Open Wearables Unified API kini menyatu langsung di FedCaretex-BackendAI
  /// (`/api/v1/users/{id}/summaries/daily`). Bisa tetap dioverride terpisah jika perlu.
  static const String _envWearablesUrl = String.fromEnvironment(
    'OPEN_WEARABLES_URL',
    defaultValue: '',
  );

  static const String _kPrefApiBase = 'fedcaretex_api_base_url_v1';
  static const String _kPrefWearablesBase = 'fedcaretex_wearables_base_url_v1';

  static String? _overrideBaseUrl;
  static String? _overrideWearablesUrl;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedApi = prefs.getString(_kPrefApiBase)?.trim();
      final savedOw = prefs.getString(_kPrefWearablesBase)?.trim();
      if (savedApi != null && savedApi.isNotEmpty) {
        _overrideBaseUrl = _normalize(savedApi);
      }
      if (savedOw != null && savedOw.isNotEmpty) {
        _overrideWearablesUrl = _normalize(savedOw);
      }
    } catch (_) {}
  }

  static Future<void> saveOverride({
    required String apiUrl,
    required String wearablesUrl,
  }) async {
    final cleanApi = _normalize(apiUrl);
    final cleanOw = _normalize(wearablesUrl);
    _overrideBaseUrl = cleanApi.isEmpty ? null : cleanApi;
    _overrideWearablesUrl = cleanOw.isEmpty ? null : cleanOw;

    final prefs = await SharedPreferences.getInstance();
    if (_overrideBaseUrl != null) {
      await prefs.setString(_kPrefApiBase, _overrideBaseUrl!);
    } else {
      await prefs.remove(_kPrefApiBase);
    }
    if (_overrideWearablesUrl != null) {
      await prefs.setString(_kPrefWearablesBase, _overrideWearablesUrl!);
    } else {
      await prefs.remove(_kPrefWearablesBase);
    }
  }

  static Future<void> resetToDefault() async {
    _overrideBaseUrl = null;
    _overrideWearablesUrl = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kPrefApiBase);
    await prefs.remove(_kPrefWearablesBase);
  }

  static String _normalize(String url) {
    var trimmed = url.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static String get baseUrl => _overrideBaseUrl ?? _envBaseUrl;
  static String get openWearablesBaseUrl {
    if (_overrideWearablesUrl != null && _overrideWearablesUrl!.isNotEmpty) {
      return _overrideWearablesUrl!;
    }
    if (_envWearablesUrl.isNotEmpty) return _envWearablesUrl;
    return baseUrl;
  }

  // ── Endpoint Backend FedCaretex AI ───────────────────────
  static String get healthUrl => '$baseUrl/health';
  static String get predictUrl => '$baseUrl/predict';
  static String get whatIfPredictUrl => '$baseUrl/predict/what-if';
  static String get verifyChainUrl => '$baseUrl/audit/verify-chain';

  // ── Endpoint Open Wearables Unified API ──────────────────
  static String openWearablesSummaryUrl(String userId) =>
      '$openWearablesBaseUrl/api/v1/users/$userId/summaries/daily';

  static String openWearablesConnectUrl(String providerId) =>
      '$openWearablesBaseUrl/api/v1/oauth/$providerId/authorize';
}
