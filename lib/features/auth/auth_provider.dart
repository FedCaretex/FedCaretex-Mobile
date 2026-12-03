import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/network/api_client.dart';
import '../../models/prediction_models.dart';

/// Manajemen sesi autentikasi riil (Email/Password + Google Sign-In + Sign in with Apple).
class AuthNotifier extends StateNotifier<AuthSession?> {
  AuthNotifier() : super(null) {
    _restore();
  }

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userId = prefs.getString('user_id');
    final name = prefs.getString('name');
    final email = prefs.getString('email');
    final photoUrl = prefs.getString('photo_url');
    if (token != null &&
        token.isNotEmpty &&
        token != 'local-demo' &&
        userId != null &&
        name != null &&
        email != null) {
      apiClient.setAuthToken(token);
      state = AuthSession(
        token: token,
        userId: userId,
        name: name,
        email: email,
        photoUrl: photoUrl,
      );
    }
  }

  Future<void> login(String email, String password) async {
    final json = await apiClient.post('/auth/login', body: {
      'email': email,
      'password': password,
    });
    await _persist(AuthSession.fromJson(json));
  }

  Future<void> register(String name, String email, String password) async {
    final json = await apiClient.post('/auth/register', body: {
      'name': name,
      'email': email,
      'password': password,
    });
    await _persist(AuthSession.fromJson(json));
  }

  /// Membuka pemilih akun Google native Android/iOS lalu langsung masuk lewat `/auth/oauth`.
  Future<void> signInWithGoogle() async {
    // Sign out dulu agar pemilih akun Google selalu muncul jika ada banyak akun di HP.
    try {
      await _googleSignIn.signOut();
    } catch (_) {}

    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw ApiException('Pemilihan akun Google dibatalkan.');
    }

    final auth = await account.authentication;
    final json = await apiClient.post('/auth/oauth', body: {
      'provider': 'google',
      'email': account.email,
      'name': account.displayName ?? account.email.split('@').first,
      'id_token': auth.idToken,
      'photo_url': account.photoUrl,
    });
    await _persist(AuthSession.fromJson(json));
  }

  /// Membuka pemilih Apple ID native (iOS/macOS) lalu langsung masuk lewat `/auth/oauth`.
  Future<void> signInWithApple() async {
    final available = await SignInWithApple.isAvailable();
    if (!available) {
      throw ApiException(
        defaultTargetPlatform == TargetPlatform.android
            ? 'Masuk dengan Apple hanya tersedia native di perangkat iOS/macOS. Di Android gunakan akun Google atau Email.'
            : 'Sign in with Apple tidak tersedia di perangkat ini.',
      );
    }

    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );

    final email = credential.email ??
        '${credential.userIdentifier ?? 'apple_user'}@privaterelay.appleid.com';
    final fullName = [
      credential.givenName ?? '',
      credential.familyName ?? '',
    ].where((p) => p.isNotEmpty).join(' ');

    final json = await apiClient.post('/auth/oauth', body: {
      'provider': 'apple',
      'email': email,
      'name': fullName.isNotEmpty ? fullName : 'Pengguna Apple',
      'id_token': credential.identityToken,
    });
    await _persist(AuthSession.fromJson(json));
  }

  Future<void> _persist(AuthSession session) async {
    apiClient.setAuthToken(session.token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', session.token);
    await prefs.setString('user_id', session.userId);
    await prefs.setString('name', session.name);
    await prefs.setString('email', session.email);
    if (session.photoUrl != null && session.photoUrl!.isNotEmpty) {
      await prefs.setString('photo_url', session.photoUrl!);
    } else {
      await prefs.remove('photo_url');
    }
    state = session;
  }

  Future<void> logout() async {
    try {
      await apiClient.post('/auth/logout');
    } catch (_) {}
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    apiClient.setAuthToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_id');
    await prefs.remove('name');
    await prefs.remove('email');
    await prefs.remove('photo_url');
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthSession?>((ref) {
  return AuthNotifier();
});
