import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/ui_kit/ui_kit.dart';
import '../medication_screen.dart';

/// Bottom sheet modern untuk menambah jadwal obat baru (FigCraft v5).
class AddMedSheet {
  static Future<void> show(BuildContext context, WidgetRef ref) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddMedSheetBody(ref: ref),
    );
  }
}

class _AddMedSheetBody extends StatefulWidget {
  final WidgetRef ref;

  const _AddMedSheetBody({required this.ref});

  @override
  State<_AddMedSheetBody> createState() => _AddMedSheetBodyState();
}

class _AddMedSheetBodyState extends State<_AddMedSheetBody> {
  final _nameCtrl = TextEditingController();
  final _doseCtrl = TextEditingController();

  String _timeSlot = '08:00';
  String _mealRule = 'Sesudah makan';

  static const _timeOptions = <AppDropdownOption<String>>[
    AppDropdownOption(value: '07:00', label: '07:00 • Pagi awal'),
    AppDropdownOption(value: '08:00', label: '08:00 • Setelah sarapan'),
    AppDropdownOption(value: '12:00', label: '12:00 • Siang hari'),
    AppDropdownOption(value: '18:00', label: '18:00 • Sore / makan malam'),
    AppDropdownOption(value: '21:00', label: '21:00 • Sebelum tidur'),
  ];

  static const _mealOptions = <AppDropdownOption<String>>[
    AppDropdownOption(value: 'Sesudah makan', label: 'Sesudah makan'),
    AppDropdownOption(value: 'Sebelum makan', label: 'Sebelum makan'),
    AppDropdownOption(value: 'Saat makan', label: 'Bersamaan saat makan'),
    AppDropdownOption(value: 'Sebelum tidur', label: 'Sebelum tidur'),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _doseCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    final doseRaw = _doseCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nama obat terlebih dahulu.')),
      );
      return;
    }

    final doseText = doseRaw.isEmpty ? _mealRule : '$doseRaw ($_mealRule)';
    widget.ref.read(medicationProvider.notifier).addMed(
          name: name,
          dose: doseText,
          time: _timeSlot,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Jadwal $name ($_timeSlot) ditambahkan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, inset + 24),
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
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tambah Jadwal Obat',
                          style: AppTypography.sectionTitle()),
                      Text(
                        'Catat dosis dan waktu minum agar tidak terlewat.',
                        style: AppTypography.label(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.close,
                  size: 36,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _nameCtrl,
              label: 'Nama Obat / Suplemen',
              hint: 'Contoh: Metformin, Vitamin D3',
              prefixIcon: AppIcons.pill,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _doseCtrl,
              label: 'Dosis',
              hint: 'Contoh: 500 mg (1 tablet)',
            ),
            const SizedBox(height: 12),
            AppDropdownField<String>(
              label: 'Waktu Minum',
              sheetTitle: 'Pilih Jam Pengingat',
              value: _timeSlot,
              options: _timeOptions,
              prefixIcon: AppIcons.calendar,
              onChanged: (v) => setState(() => _timeSlot = v),
            ),
            const SizedBox(height: 12),
            AppDropdownField<String>(
              label: 'Aturan Pakai',
              sheetTitle: 'Pilih Aturan Minum',
              value: _mealRule,
              options: _mealOptions,
              onChanged: (v) => setState(() => _mealRule = v),
            ),
            const SizedBox(height: 20),
            AppPrimaryButton(
              label: 'Simpan Jadwal Obat',
              leadingIcon: AppIcons.check,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
