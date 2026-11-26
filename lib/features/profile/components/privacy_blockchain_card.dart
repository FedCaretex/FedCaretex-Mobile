/// ====================================================================
/// File: privacy_blockchain_card.dart
/// --------------------------------------------------------------------
/// Kartu Status Privasi Federated Learning & Audit Trail Blockchain EVM
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../services/profile_provider.dart';

class PrivacyBlockchainCard extends StatelessWidget {
  final PatientProfile profile;
  final ValueChanged<bool> onToggleFl;

  const PrivacyBlockchainCard({
    super.key,
    required this.profile,
    required this.onToggleFl,
  });

  @override
  Widget build(BuildContext context) {
    final shortAddress = profile.walletAddress.length > 16
        ? '${profile.walletAddress.substring(0, 10)}...${profile.walletAddress.substring(profile.walletAddress.length - 6)}'
        : profile.walletAddress;

    return Container(
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.cardMint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shield_outlined,
                    size: 18, color: AppColors.success),
              ),
              const SizedBox(width: 10),
              Text(
                'Privasi & Blockchain Node',
                style: GoogleFonts.quicksand(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: profile.isFlParticipant,
            onChanged: onToggleFl,
            activeColor: AppColors.primary,
            title: Text(
              'Partisipasi Pelatihan FL Lokal',
              style: GoogleFonts.quicksand(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
            subtitle: Text(
              'Data mentah tidak pernah keluar dari perangkat. Hanya bobot terproteksi noise yang diagregasikan.',
              style: GoogleFonts.quicksand(
                fontSize: 11,
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.token_outlined, size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'EVM Audit Trail Node:',
                style: GoogleFonts.quicksand(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const Spacer(),
              Text(
                shortAddress,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.lock_clock_outlined, size: 16, color: AppColors.success),
              const SizedBox(width: 8),
              Text(
                'Differential Privacy Budget:',
                style: GoogleFonts.quicksand(
                  fontSize: 12,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const Spacer(),
              Text(
                'C=0.1, σ=1.0 (ε ≈ 5.3)',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
