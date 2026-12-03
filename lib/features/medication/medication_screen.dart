import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import 'components/add_med_sheet.dart';

class MedItem {
  final String id, name, dose, time;
  final bool isTaken;

  const MedItem({
    required this.id,
    required this.name,
    required this.dose,
    required this.time,
    this.isTaken = false,
  });

  MedItem copyWith({bool? isTaken}) => MedItem(
        id: id,
        name: name,
        dose: dose,
        time: time,
        isTaken: isTaken ?? this.isTaken,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dose': dose,
        'time': time,
        'isTaken': isTaken,
      };

  factory MedItem.fromJson(Map<String, dynamic> json) => MedItem(
        id: json['id'] as String,
        name: json['name'] as String,
        dose: json['dose'] as String,
        time: json['time'] as String,
        isTaken: json['isTaken'] as bool? ?? false,
      );
}

class MedNotifier extends StateNotifier<List<MedItem>> {
  MedNotifier() : super(const []) {
    _restore();
  }

  static const _kPrefMeds = 'fedcaretex_meds_list_v2';
  static const _kPrefLastResetDate = 'fedcaretex_meds_reset_date_v2';

  String _todayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  List<MedItem> _sorted(List<MedItem> items) {
    final copy = [...items];
    copy.sort((a, b) => a.time.compareTo(b.time));
    return copy;
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_kPrefMeds);
      final today = _todayKey();
      final lastReset = prefs.getString(_kPrefLastResetDate);

      if (list != null && list.isNotEmpty) {
        var loaded = list
            .map((s) => MedItem.fromJson(jsonDecode(s) as Map<String, dynamic>))
            .toList();
        // Reset status diminum otomatis setiap pergantian hari agar jadwal jam konsisten
        if (lastReset != today) {
          loaded = loaded.map((m) => m.copyWith(isTaken: false)).toList();
          await prefs.setString(_kPrefLastResetDate, today);
        }
        state = _sorted(loaded);
        await _save();
      } else {
        await prefs.setString(_kPrefLastResetDate, today);
        state = const [];
      }
    } catch (_) {
      state = const [];
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.map((m) => jsonEncode(m.toJson())).toList();
      await prefs.setStringList(_kPrefMeds, list);
    } catch (_) {}
  }

  void toggle(String id) {
    state = state
        .map((m) => m.id == id ? m.copyWith(isTaken: !m.isTaken) : m)
        .toList();
    _save();
  }

  void addMed({
    required String name,
    required String dose,
    required String time,
  }) {
    final newItem = MedItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      dose: dose,
      time: time,
    );
    state = _sorted([...state, newItem]);
    _save();
  }

  void removeMed(String id) {
    state = state.where((m) => m.id != id).toList();
    _save();
  }
}

final medicationProvider = StateNotifierProvider<MedNotifier, List<MedItem>>(
  (ref) => MedNotifier(),
);

/// Layar Jadwal & Pengingat Obat (FedCaretex v5 — Pastel Glass × Obsidian).
class MedicationScreen extends ConsumerStatefulWidget {
  const MedicationScreen({super.key});

  @override
  ConsumerState<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends ConsumerState<MedicationScreen> {
  static const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  late final List<int> _dates = () {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)).day);
  }();

  late int _selectedDayIndex = DateTime.now().weekday - 1;

  @override
  Widget build(BuildContext context) {
    final meds = ref.watch(medicationProvider);
    final taken = meds.where((m) => m.isTaken).length;
    final canPop = Navigator.of(context).canPop();

    return PastelMeshScaffold(
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            // ── Header ──────────────────────────────────────
            Row(
              children: [
                if (canPop) ...[
                  AppCircleIconButton(
                    icon: AppIcons.arrowLeft,
                    size: 40,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jadwal', style: AppTypography.pageTitleLight()),
                      Text(
                        'Minum Obat',
                        style: AppTypography.pageTitleBoldItalic(),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.add,
                  dark: true,
                  tooltip: 'Tambah obat',
                  onPressed: () => AddMedSheet.show(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Strip Kalender Mingguan ─────────────────────
            SizedBox(
              height: 68,
              child: Row(
                children: List.generate(7, (i) {
                  final active = i == _selectedDayIndex;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i == 6 ? 0 : 6),
                      child: AppTapScale(
                        onTap: () => setState(() => _selectedDayIndex = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.obsidian
                                : AppColors.glassWhite,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: active
                                  ? AppColors.obsidian
                                  : AppColors.borderSubtle,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _days[i],
                                style: AppTypography.microBadge(
                                  color: active
                                      ? AppColors.textOnDarkMuted
                                      : AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_dates[i]}',
                                style: AppTypography.cardTitle(
                                  color: active
                                      ? Colors.white
                                      : AppColors.obsidian,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            // ── Ringkasan Kepatuhan Hari Ini ────────────────
            ObsidianHeroCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kepatuhan Hari Ini',
                          style: AppTypography.label(
                            color: AppColors.textOnDarkMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$taken dari ${meds.length} obat diminum',
                          style: AppTypography.kpiMedium(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge.done(
                    label: meds.isEmpty
                        ? '0%'
                        : '${((taken / meds.length) * 100).round()}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Daftar Obat ─────────────────────────────────
            if (meds.isEmpty)
              GlassCard(
                child: Column(
                  children: [
                    Text(
                      'Belum ada jadwal obat tersimpan.',
                      style: AppTypography.cardTitle(),
                    ),
                    const SizedBox(height: 12),
                    AppPrimaryButton(
                      label: 'Tambah Obat Pertama',
                      leadingIcon: AppIcons.add,
                      height: 46,
                      onPressed: () => AddMedSheet.show(context, ref),
                    ),
                  ],
                ),
              )
            else
              ...meds.map(
                (med) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderRadius: 20,
                    onTap: () =>
                        ref.read(medicationProvider.notifier).toggle(med.id),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: med.isTaken
                                ? AppColors.obsidian
                                : AppColors.canvas,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Icon(
                            med.isTaken ? AppIcons.check : AppIcons.pill,
                            size: 18,
                            color: med.isTaken
                                ? Colors.white
                                : AppColors.obsidian,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                med.name,
                                style: AppTypography.cardTitle().copyWith(
                                  decoration: med.isTaken
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: med.isTaken
                                      ? AppColors.textMuted
                                      : AppColors.obsidian,
                                ),
                              ),
                              Text(
                                '${med.time} • ${med.dose}',
                                style: AppTypography.label(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus jadwal',
                          icon: const Icon(
                            AppIcons.trash,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => ref
                              .read(medicationProvider.notifier)
                              .removeMed(med.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            AppPrimaryButton(
              label: 'Tambah Jadwal Obat',
              leadingIcon: AppIcons.add,
              onPressed: () => AddMedSheet.show(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
