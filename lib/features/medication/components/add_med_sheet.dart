import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/ui_kit/ui_kit.dart';
import '../medication_screen.dart';

/// Bottom sheet tambah jadwal obat dengan Time Picker 24 jam konsisten.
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

  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  String _mealRule = 'Sesudah makan';

  static const _quickTimes = [
    TimeOfDay(hour: 7, minute: 0),
    TimeOfDay(hour: 8, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 18, minute: 0),
    TimeOfDay(hour: 21, minute: 0),
  ];

  static const _mealOptions = <AppDropdownOption<String>>[
    AppDropdownOption(value: 'Sesudah makan', label: 'Sesudah makan'),
    AppDropdownOption(value: 'Sebelum makan', label: 'Sebelum makan'),
    AppDropdownOption(value: 'Saat makan', label: 'Bersamaan saat makan'),
    AppDropdownOption(value: 'Sebelum tidur', label: 'Sebelum tidur'),
  ];

  String _formatTime(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (ctx, child) {
        return MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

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

    final formattedTime = _formatTime(_selectedTime);
    final doseText = doseRaw.isEmpty ? _mealRule : '$doseRaw ($_mealRule)';
    widget.ref.read(medicationProvider.notifier).addMed(
          name: name,
          dose: doseText,
          time: formattedTime,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Jadwal konsisten $name pukul $formattedTime disimpan.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final formatted = _formatTime(_selectedTime);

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
                        'Atur jam minum harian yang konsisten setiap hari.',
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
            const SizedBox(height: 14),

            // ── Pemilih Jam Konsisten (24 Jam) ───────────────
            Text(
              'Jam Minum Konsisten (Harian)',
              style: AppTypography.label(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 6),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              borderRadius: 18,
              onTap: _pickTime,
              child: Row(
                children: [
                  const Icon(AppIcons.calendar,
                      size: 18, color: AppColors.obsidian),
                  const SizedBox(width: 10),
                  Text(
                    '$formatted WIB',
                    style: AppTypography.kpiMedium(),
                  ),
                  const Spacer(),
                  Text(
                    'Ubah Jam',
                    style: AppTypography.label(color: AppColors.obsidian)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickTimes.map((t) {
                  final label = _formatTime(t);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: AppFilterChip(
                      label: label,
                      selected: label == formatted,
                      onTap: () => setState(() => _selectedTime = t),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            AppDropdownField<String>(
              label: 'Aturan Pakai',
              sheetTitle: 'Pilih Aturan Minum',
              value: _mealRule,
              options: _mealOptions,
              onChanged: (v) => setState(() => _mealRule = v),
            ),
            const SizedBox(height: 20),
            AppPrimaryButton(
              label: 'Simpan Jadwal Konsisten',
              leadingIcon: AppIcons.check,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
