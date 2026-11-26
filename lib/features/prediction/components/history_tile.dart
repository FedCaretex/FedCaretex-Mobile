/// ====================================================================
/// File: history_tile.dart
/// --------------------------------------------------------------------
/// Komponen Tile Riwayat Skrining Mandiri Tersimpan
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/prediction_models.dart';

class HistoryTile extends StatelessWidget {
  final HistoryItem item;
  const HistoryTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Risiko ${item.category}',
                    style: GoogleFonts.quicksand(fontWeight: FontWeight.bold)),
                Text(
                  'Faktor utama: ${item.topFeature}',
                  style: GoogleFonts.quicksand(
                      fontSize: 12, color: AppColors.textSecondaryLight),
                ),
              ],
            ),
          ),
          Text('${item.riskScore.toStringAsFixed(0)}%',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
