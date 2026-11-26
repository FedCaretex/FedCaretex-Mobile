/// ====================================================================
/// File: input_clinical_card.dart
/// --------------------------------------------------------------------
/// Komponen Kartu Formulir Input Klinis Pasien (8 Fitur Kaggle/Pima)
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../fl_engine/data.dart';

InputDecoration _dec(String label) => InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.backgroundLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );

class InputClinicalCard extends StatelessWidget {
  final Map<String, TextEditingController> controllers;
  final String gender;
  final String smoking;
  final bool hypertension;
  final bool heartDisease;
  final bool onDevice;
  final bool loading;
  final bool filling;
  final ValueChanged<String> onGender;
  final ValueChanged<String> onSmoking;
  final ValueChanged<bool> onHypertension;
  final ValueChanged<bool> onHeartDisease;
  final ValueChanged<bool> onOnDevice;
  final VoidCallback onFillDemo;
  final VoidCallback onSubmit;

  const InputClinicalCard({
    super.key,
    required this.controllers,
    required this.gender,
    required this.smoking,
    required this.hypertension,
    required this.heartDisease,
    required this.onDevice,
    required this.loading,
    required this.filling,
    required this.onGender,
    required this.onSmoking,
    required this.onHypertension,
    required this.onHeartDisease,
    required this.onOnDevice,
    required this.onFillDemo,
    required this.onSubmit,
  });

  static const genderLabels = {
    'Female': 'Perempuan',
    'Male': 'Laki-laki',
    'Other': 'Lainnya',
  };
  static const smokingLabels = {
    'No Info': 'Tidak ada info',
    'never': 'Tidak pernah',
    'former': 'Mantan perokok',
    'current': 'Perokok aktif',
    'not current': 'Bukan perokok saat ini',
    'ever': 'Pernah merokok',
  };

  Widget _numField(String key, String label, double width) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controllers[key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: _dec(label),
      ),
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> items,
    Map<String, String> labels,
    ValueChanged<String> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: items.contains(value) ? value : items.first,
      decoration: _dec(label),
      items: items
          .map((v) => DropdownMenuItem(
                value: v,
                child: Text(labels[v] ?? v, style: GoogleFonts.quicksand()),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: onDevice
                  ? AppColors.cardMint
                  : AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  onDevice ? Icons.security_rounded : Icons.cloud_outlined,
                  size: 20,
                  color: onDevice ? AppColors.success : AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        onDevice ? 'Inference On-Device (Privat)' : 'Inference Server',
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                      Text(
                        onDevice
                            ? 'Data kesehatan tidak keluar dari HP'
                            : 'Kirim ke backend AI',
                        style: GoogleFonts.quicksand(
                          fontSize: 10.5,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: onDevice,
                  activeColor: AppColors.primary,
                  onChanged: onOnDevice,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _numField('age', 'Usia (tahun)', w),
                  _numField('bmi', 'BMI (kg/m²)', w),
                  _numField('hba1c', 'HbA1c (%)', w),
                  _numField('glucose', 'Glukosa darah', w),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          _dropdown(
              'Jenis kelamin', gender, ClinicalData.genderCats, genderLabels, onGender),
          const SizedBox(height: 10),
          _dropdown('Riwayat merokok', smoking, ClinicalData.smokingCats,
              smokingLabels, onSmoking),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: hypertension,
            onChanged: onHypertension,
            title: Text('Riwayat hipertensi', style: GoogleFonts.quicksand()),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: heartDisease,
            onChanged: onHeartDisease,
            title: Text('Riwayat penyakit jantung', style: GoogleFonts.quicksand()),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: loading ? null : onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text('Lihat hasil & penjelasan SHAP',
                      style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: (loading || filling) ? null : onFillDemo,
              child: Text(
                filling ? 'Mengambil data contoh...' : 'Isi dengan data contoh (demo)',
                style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryLight),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
