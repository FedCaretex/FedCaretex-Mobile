/// ====================================================================
/// File: medication_preview_card.dart
/// --------------------------------------------------------------------
/// Komponen Pratinjau Jadwal Obat di Dashboard
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../medication/medication_screen.dart';

class MedicationPreviewCard extends ConsumerWidget {
  final VoidCallback onOpen;

  const MedicationPreviewCard({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meds = ref.watch(medicationProvider);
    final takenCount = meds.where((m) => m.isTaken).length;
    final firstUpcoming = meds.firstWhere(
      (m) => !m.isTaken,
      orElse: () => meds.isNotEmpty
          ? meds.first
          : const MedItem(
              id: '0',
              name: 'Belum ada obat terjadwal',
              dose: 'Ketuk untuk menambahkan',
              time: '--:--',
            ),
    );

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cardPink,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.medication_rounded, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    firstUpcoming.name,
                    style: GoogleFonts.quicksand(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    meds.isEmpty
                        ? 'Kelola jadwal obat & vitamin harian'
                        : '$takenCount dari ${meds.length} obat sudah diminum (${firstUpcoming.dose} pukul ${firstUpcoming.time})',
                    style: GoogleFonts.quicksand(
                      fontSize: 11.5,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}
