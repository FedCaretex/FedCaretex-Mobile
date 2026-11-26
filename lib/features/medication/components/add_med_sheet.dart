/// ====================================================================
/// File: add_med_sheet.dart
/// --------------------------------------------------------------------
/// Modal Bottom Sheet Formulir Penambahan Obat Baru
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../medication_screen.dart';

class AddMedSheet {
  static void show(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController(text: '1 tablet sesudah makan');
    String selectedTime = '08:00';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              left: 20,
              right: 20,
              top: 14,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Tambah Obat Baru',
                    style: GoogleFonts.quicksand(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Catat obat, vitamin, atau terapi diabetes Anda.',
                    style: GoogleFonts.quicksand(
                      fontSize: 12.5,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Obat / Suplemen',
                      hintText: 'Contoh: Metformin 500mg',
                      filled: true,
                      fillColor: AppColors.backgroundLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: doseCtrl,
                    decoration: InputDecoration(
                      labelText: 'Dosis & Aturan Minum',
                      hintText: 'Contoh: 1 tablet sesudah sarapan',
                      filled: true,
                      fillColor: AppColors.backgroundLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Waktu Konsumsi:',
                    style: GoogleFonts.quicksand(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _timeChip('07:00 (Pagi)', '07:00', selectedTime, (t) {
                        setSheetState(() => selectedTime = t);
                      }),
                      _timeChip('08:00 (Sarapan)', '08:00', selectedTime, (t) {
                        setSheetState(() => selectedTime = t);
                      }),
                      _timeChip('12:00 (Siang)', '12:00', selectedTime, (t) {
                        setSheetState(() => selectedTime = t);
                      }),
                      _timeChip('18:00 (Sore)', '18:00', selectedTime, (t) {
                        setSheetState(() => selectedTime = t);
                      }),
                      _timeChip('21:00 (Malam)', '21:00', selectedTime, (t) {
                        setSheetState(() => selectedTime = t);
                      }),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final dose = doseCtrl.text.trim();
                        if (name.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Nama obat tidak boleh kosong.')),
                          );
                          return;
                        }
                        ref.read(medicationProvider.notifier).addMed(
                              name: name,
                              dose: dose.isEmpty ? 'Sesuai anjuran' : dose,
                              time: selectedTime,
                            );
                        Navigator.pop(sheetCtx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Obat "$name" berhasil ditambahkan.')),
                        );
                      },
                      child: Text(
                        'Simpan Jadwal Obat',
                        style: GoogleFonts.quicksand(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _timeChip(
    String label,
    String timeVal,
    String currentSelected,
    ValueChanged<String> onSelect,
  ) {
    final isSelected = timeVal == currentSelected;
    return ChoiceChip(
      label: Text(label, style: GoogleFonts.quicksand(fontSize: 12)),
      selected: isSelected,
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primaryDark : AppColors.textPrimaryLight,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (_) => onSelect(timeVal),
    );
  }
}
