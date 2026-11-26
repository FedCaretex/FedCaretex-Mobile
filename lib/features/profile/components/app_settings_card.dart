/// ====================================================================
/// File: app_settings_card.dart
/// --------------------------------------------------------------------
/// Preferensi Aplikasi, Bersihkan Cache & Info Riset Skripsi
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class AppSettingsCard extends StatelessWidget {
  final VoidCallback onClearCache;
  final VoidCallback onAboutResearch;
  final VoidCallback onLogout;

  const AppSettingsCard({
    super.key,
    required this.onClearCache,
    required this.onAboutResearch,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _SettingTile(
            icon: Icons.cleaning_services_outlined,
            iconColor: AppColors.warning,
            title: 'Bersihkan Cache Sesi Skrining',
            subtitle: 'Reset hasil prediksi dan input formulir lokal',
            onTap: onClearCache,
          ),
          const Divider(height: 1),
          _SettingTile(
            icon: Icons.school_outlined,
            iconColor: AppColors.primary,
            title: 'Tentang Riset & Tim Skripsi',
            subtitle: 'FedCaretex Architecture & Lisensi Riset',
            onTap: onAboutResearch,
          ),
          const Divider(height: 1),
          _SettingTile(
            icon: Icons.logout_rounded,
            iconColor: AppColors.error,
            title: 'Keluar / Ganti Akun Pasien',
            subtitle: 'Kembali ke halaman autentikasi',
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.quicksand(
          fontWeight: FontWeight.bold,
          fontSize: 14,
          color: AppColors.textPrimaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.quicksand(
          fontSize: 11,
          color: AppColors.textSecondaryLight,
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.black26),
      onTap: onTap,
    );
  }
}
