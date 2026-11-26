/// ====================================================================
/// File: medication_screen.dart
/// --------------------------------------------------------------------
/// Layar Jadwal & Pengingat Obat Terintegrasi
/// Modular, bersih, dan memuat subkomponen yang terisolasi.
/// ====================================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import 'components/add_med_sheet.dart';
import 'components/med_card.dart';

// ── Model ─────────────────────────────────────────────────────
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

// ── Provider ──────────────────────────────────────────────────
class MedNotifier extends StateNotifier<List<MedItem>> {
  MedNotifier() : super(const []) {
    _restore();
  }

  static const _kPrefMeds = 'fedcaretex_meds_list_v1';

  static const _defaultMeds = [
    MedItem(id: '1', name: 'Metformin', dose: '500 mg (1 tab sesudah makan)', time: '08:00', isTaken: true),
    MedItem(id: '2', name: 'Glipizide', dose: '5 mg (sebelum makan siang)', time: '12:00'),
    MedItem(id: '3', name: 'Atorvastatin', dose: '10 mg (sebelum tidur)', time: '21:00'),
    MedItem(id: '4', name: 'Vitamin D3', dose: '1000 IU (sesudah sarapan)', time: '08:00', isTaken: true),
  ];

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_kPrefMeds);
      if (list != null && list.isNotEmpty) {
        state = list.map((s) => MedItem.fromJson(jsonDecode(s) as Map<String, dynamic>)).toList();
      } else {
        state = _defaultMeds;
        _save();
      }
    } catch (_) {
      state = _defaultMeds;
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

  void addMed({required String name, required String dose, required String time}) {
    final newItem = MedItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      dose: dose,
      time: time,
      isTaken: false,
    );
    state = [...state, newItem];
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

// ── Screen ────────────────────────────────────────────────────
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

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: FloatingActionButton.extended(
          onPressed: () => AddMedSheet.show(context, ref),
          elevation: 2,
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            'Tambah Obat',
            style: GoogleFonts.quicksand(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Jadwal Obat',
                    style: GoogleFonts.quicksand(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        meds.isEmpty
                            ? 'Belum ada obat terjadwal'
                            : '$taken/${meds.length} obat diminum',
                        style: GoogleFonts.quicksand(fontSize: 13, color: AppColors.textSecondaryLight),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: meds.isEmpty ? 0 : taken / meds.length,
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: 7,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final isSelected = i == _selectedDayIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedDayIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutCubic,
                            width: 52,
                            decoration: BoxDecoration(
                              gradient: isSelected ? AppColors.primaryGradient : null,
                              color: isSelected ? null : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary.withValues(alpha: 0.3),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      )
                                    ]
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.04),
                                        blurRadius: 6,
                                      )
                                    ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _days[i],
                                  style: GoogleFonts.quicksand(
                                    fontSize: 11,
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.8)
                                        : AppColors.textSecondaryLight,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_dates[i]}',
                                  style: GoogleFonts.inter(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : AppColors.textPrimaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: meds.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.medication_outlined, size: 56, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Belum Ada Jadwal Obat',
                            style: GoogleFonts.quicksand(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ketuk tombol "+ Tambah Obat" di bawah untuk mencatat.',
                            style: GoogleFonts.quicksand(fontSize: 12.5, color: AppColors.textSecondaryLight),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 140),
                      itemCount: meds.length,
                      itemBuilder: (_, i) {
                        final med = meds[i];
                        return MedCard(
                          key: ValueKey('${med.id}_${med.isTaken}'),
                          med: med,
                          onToggle: () => ref.read(medicationProvider.notifier).toggle(med.id),
                          onDelete: () => ref.read(medicationProvider.notifier).removeMed(med.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
