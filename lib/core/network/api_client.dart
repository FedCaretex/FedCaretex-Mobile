import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  String? _authToken;

  static const Duration _timeout = Duration(seconds: 20);

  void setAuthToken(String? token) {
    _authToken = (token == null || token.trim().isEmpty) ? null : token.trim();
  }

  Map<String, String> _headers({bool jsonBody = false}) {
    final headers = <String, String>{};
    if (jsonBody) headers['Content-Type'] = 'application/json';
    if (_authToken != null) headers['Authorization'] = 'Bearer $_authToken';
    return headers;
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final res = await _client
        .post(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: _headers(jsonBody: true),
          body: jsonEncode(body ?? {}),
        )
        .timeout(_timeout);
    return _decode(res) as Map<String, dynamic>;
  }

  Future<dynamic> get(String path) async {
    final res = await _client
        .get(
          Uri.parse('${ApiConfig.baseUrl}$path'),
          headers: _headers(),
        )
        .timeout(_timeout);
    return _decode(res);
  }

  /// Cek kesehatan server AI (untuk tombol Tes Koneksi di Pengaturan Server).
  Future<bool> checkHealth({String? customBaseUrl}) async {
    try {
      final base = (customBaseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');
      final res = await _client
          .get(Uri.parse('$base/health'))
          .timeout(const Duration(seconds: 8));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  dynamic _decode(http.Response res) {
    final dynamic decoded = res.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 400) {
      throw ApiException(_errorMessage(decoded, res.statusCode), res.statusCode);
    }
    return decoded;
  }

  String _errorMessage(dynamic body, int status) {
    if (body is Map<String, dynamic>) {
      final detail = body['detail'];
      if (detail is String && detail.isNotEmpty) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] is String) {
          return first['msg'] as String;
        }
      }
      final msg = body['message'];
      if (msg is String && msg.isNotEmpty) return msg;
    }
    return 'Permintaan gagal (HTTP $status).';
  }
}

final apiClient = ApiClient();
