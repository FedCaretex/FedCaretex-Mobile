/// ====================================================================
/// File: profile_provider.dart
/// --------------------------------------------------------------------
/// Provider state profil pasien & preferensi privasi Federated Learning
/// Terkoneksi persisten dengan SharedPreferences.
/// ====================================================================

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/auth_provider.dart';

class PatientProfile {
  final String name;
  final int age;
  final String gender;
  final double height; // cm
  final double weight; // kg
  final String bloodType;
  final bool isFlParticipant;
  final String clientId;
  final String walletAddress;

  const PatientProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.bloodType,
    required this.isFlParticipant,
    required this.clientId,
    required this.walletAddress,
  });

  double get bmi {
    if (height <= 0) return 0;
    final hMeter = height / 100.0;
    return weight / (hMeter * hMeter);
  }

  PatientProfile copyWith({
    String? name,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? bloodType,
    bool? isFlParticipant,
    String? clientId,
    String? walletAddress,
  }) {
    return PatientProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bloodType: bloodType ?? this.bloodType,
      isFlParticipant: isFlParticipant ?? this.isFlParticipant,
      clientId: clientId ?? this.clientId,
      walletAddress: walletAddress ?? this.walletAddress,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gender': gender,
        'height': height,
        'weight': weight,
        'blood_type': bloodType,
        'is_fl_participant': isFlParticipant,
        'client_id': clientId,
        'wallet_address': walletAddress,
      };

  factory PatientProfile.fromJson(Map<String, dynamic> json) => PatientProfile(
        name: json['name'] as String? ?? 'Nuril Anwar',
        age: (json['age'] as num?)?.toInt() ?? 23,
        gender: json['gender'] as String? ?? 'Laki-laki',
        height: (json['height'] as num?)?.toDouble() ?? 172.0,
        weight: (json['weight'] as num?)?.toDouble() ?? 68.0,
        bloodType: json['blood_type'] as String? ?? 'O+',
        isFlParticipant: json['is_fl_participant'] as bool? ?? true,
        clientId: json['client_id'] as String? ?? 'client_fed_4892c',
        walletAddress: json['wallet_address'] as String? ??
            '0x71C8360537AB1ef61e149511C4b574249a21b34F',
      );
}

class ProfileNotifier extends StateNotifier<PatientProfile> {
  ProfileNotifier(this.ref)
      : super(const PatientProfile(
          name: 'Nuril Anwar',
          age: 23,
          gender: 'Laki-laki',
          height: 172.0,
          weight: 68.0,
          bloodType: 'O+',
          isFlParticipant: true,
          clientId: 'client_fed_4892c',
          walletAddress: '0x71C8360537AB1ef61e149511C4b574249a21b34F',
        )) {
    _restore();
  }

  final Ref ref;
  static const _kPrefProfile = 'fedcaretex_patient_profile_v1';

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPrefProfile);
      if (raw != null && raw.isNotEmpty) {
        state = PatientProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } else {
        // Cek jika ada nama di Auth
        final authSession = ref.read(authProvider);
        if (authSession != null && authSession.name.isNotEmpty) {
          state = state.copyWith(name: authSession.name);
        }
        await _save();
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefProfile, jsonEncode(state.toJson()));
      // Sinkronkan nama ke auth session jika ada
      final session = ref.read(authProvider);
      if (session != null) {
        await prefs.setString('name', state.name);
      }
    } catch (_) {}
  }

  void updateProfile({
    String? name,
    int? age,
    String? gender,
    double? height,
    double? weight,
    String? bloodType,
  }) {
    state = state.copyWith(
      name: name,
      age: age,
      gender: gender,
      height: height,
      weight: weight,
      bloodType: bloodType,
    );
    _save();
  }

  void toggleFlParticipation(bool value) {
    state = state.copyWith(isFlParticipant: value);
    _save();
  }

  Future<void> clearLocalCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fedcaretex_last_result_v1');
    await prefs.remove('fedcaretex_last_input_v1');
    await prefs.remove('fedcaretex_local_history_v1');
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, PatientProfile>(
  (ref) => ProfileNotifier(ref),
);
