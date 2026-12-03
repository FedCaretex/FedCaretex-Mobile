import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/auth_provider.dart';
import '../../fl_engine/identity.dart';

class PatientProfile {
  final String name;
  final int age;
  final String gender;
  final double height; // cm
  final double weight; // kg
  final String bloodType;
  final bool isFlParticipant;
  final String clientId;

  const PatientProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.height,
    required this.weight,
    required this.bloodType,
    required this.isFlParticipant,
    required this.clientId,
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
      };

  factory PatientProfile.fromJson(Map<String, dynamic> json) => PatientProfile(
        name: (json['name'] as String?)?.trim().isNotEmpty == true
            ? json['name'] as String
            : 'Pengguna',
        age: (json['age'] as num?)?.toInt() ?? 30,
        gender: json['gender'] as String? ?? 'Laki-laki',
        height: (json['height'] as num?)?.toDouble() ?? 168.0,
        weight: (json['weight'] as num?)?.toDouble() ?? 65.0,
        bloodType: json['blood_type'] as String? ?? '-',
        isFlParticipant: json['is_fl_participant'] as bool? ?? true,
        clientId: json['client_id'] as String? ?? '',
      );
}

class ProfileNotifier extends StateNotifier<PatientProfile> {
  ProfileNotifier(this.ref)
      : super(const PatientProfile(
          name: 'Pengguna',
          age: 30,
          gender: 'Laki-laki',
          height: 168.0,
          weight: 65.0,
          bloodType: '-',
          isFlParticipant: true,
          clientId: '',
        )) {
    _restore();
  }

  final Ref ref;
  static const _kPrefProfile = 'fedcaretex_patient_profile_v2';

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final identity = await Identity.loadOrCreate();
      final authSession = ref.read(authProvider);

      final raw = prefs.getString(_kPrefProfile);
      if (raw != null && raw.isNotEmpty) {
        final loaded =
            PatientProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        state = loaded.copyWith(
          name: (authSession != null && authSession.name.isNotEmpty)
              ? authSession.name
              : loaded.name,
          clientId: identity.clientId,
        );
      } else {
        state = state.copyWith(
          name: (authSession != null && authSession.name.isNotEmpty)
              ? authSession.name
              : 'Pengguna',
          clientId: identity.clientId,
        );
        await _save();
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefProfile, jsonEncode(state.toJson()));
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
