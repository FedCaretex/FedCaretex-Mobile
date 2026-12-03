import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Chrome Web -> localhost, Android fisik (Wi-Fi lokal) -> IP laptop 192.168.220.132
  /// Bisa ditimpa saat build dengan: --dart-define=API_BASE_URL=http://<ip-atau-domain>:8000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue:
        kIsWeb ? 'http://127.0.0.1:8000' : 'http://192.168.220.132:8000',
  );

  /// Self-hosted Open Wearables REST API (`open-wearables/backend`).
  /// Bisa ditimpa saat build dengan: --dart-define=OPEN_WEARABLES_URL=http://<ip>:8001
  static const String openWearablesBaseUrl = String.fromEnvironment(
    'OPEN_WEARABLES_URL',
    defaultValue:
        kIsWeb ? 'http://127.0.0.1:8001' : 'http://192.168.220.132:8001',
  );

  // ── Endpoint Backend FedCaretex AI ───────────────────────
  static String get predictUrl => '$baseUrl/predict';
  static String get whatIfPredictUrl => '$baseUrl/predict/what-if';
  static String get verifyChainUrl => '$baseUrl/audit/verify-chain';

  // ── Endpoint Open Wearables Unified API ──────────────────
  static String openWearablesSummaryUrl(String userId) =>
      '$openWearablesBaseUrl/api/v1/users/$userId/summaries/daily';

  static String openWearablesConnectUrl(String providerId) =>
      '$openWearablesBaseUrl/api/v1/oauth/$providerId/authorize';
}
