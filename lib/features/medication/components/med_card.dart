/// ====================================================================
/// File: med_card.dart
/// --------------------------------------------------------------------
/// Komponen Kartu Checklist Pengingat Obat Pasien
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../medication_screen.dart';

class MedCard extends StatelessWidget {
  final MedItem med;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const MedCard({
    super.key,
    required this.med,
    required this.onToggle,
    required this.onDelete,
  });

  static const _colors = [
    AppColors.cardMint,
    AppColors.cardBlue,
    AppColors.cardPink,
    AppColors.cardIndigo,
    AppColors.cardPeach,
  ];

  @override
  Widget build(BuildContext context) {
    final colorIdx = (int.tryParse(med.id) ?? 0) % _colors.length;
    final cardColor = _colors[colorIdx];

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: med.isTaken ? Colors.white : cardColor,
        borderRadius: BorderRadius.circular(22),
        border: med.isTaken
            ? Border.all(
                color: AppColors.success.withValues(alpha: 0.3), width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: med.isTaken
                        ? AppColors.success
                        : Colors.white.withValues(alpha: 0.7),
                    border: Border.all(
                      color: med.isTaken
                          ? AppColors.success
                          : AppColors.textSecondaryLight.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: med.isTaken
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: med.isTaken
                              ? AppColors.textSecondaryLight
                              : AppColors.textPrimaryLight,
                          decoration:
                              med.isTaken ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        med.dose,
                        style: GoogleFonts.quicksand(
                          fontSize: 12,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 12, color: AppColors.textSecondaryLight),
                        const SizedBox(width: 4),
                        Text(
                          med.time,
                          style: GoogleFonts.quicksand(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: med.isTaken
                            ? AppColors.success.withValues(alpha: 0.12)
                            : AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        med.isTaken ? 'Diminum ✓' : 'Belum',
                        style: GoogleFonts.quicksand(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: med.isTaken
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 16, color: Colors.black38),
                  tooltip: 'Hapus obat',
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
