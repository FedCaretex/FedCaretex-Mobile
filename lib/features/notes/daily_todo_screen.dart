import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';

String _todayDateKey() {
  final now = DateTime.now();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '${now.year}-$m-$d';
}

/// Model tugas / catatan harian pasien.
/// - [repeatDaily] = true  -> berlaku setiap hari (status checklist reset otomatis tiap hari baru)
/// - [repeatDaily] = false -> berlaku hanya pada [dateKey] (hari itu saja)
class DailyTask {
  final String id;
  final String title;
  final String note;
  final bool repeatDaily;
  final String dateKey;
  final String? lastCompletedDate;

  const DailyTask({
    required this.id,
    required this.title,
    this.note = '',
    required this.repeatDaily,
    required this.dateKey,
    this.lastCompletedDate,
  });

  bool get isCompletedToday => lastCompletedDate == _todayDateKey();

  bool get isVisibleToday => repeatDaily || dateKey == _todayDateKey();

  DailyTask copyWith({
    String? title,
    String? note,
    bool? repeatDaily,
    String? lastCompletedDate,
    bool clearCompleted = false,
  }) {
    return DailyTask(
      id: id,
      title: title ?? this.title,
      note: note ?? this.note,
      repeatDaily: repeatDaily ?? this.repeatDaily,
      dateKey: dateKey,
      lastCompletedDate:
          clearCompleted ? null : (lastCompletedDate ?? this.lastCompletedDate),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'note': note,
        'repeatDaily': repeatDaily,
        'dateKey': dateKey,
        'lastCompletedDate': lastCompletedDate,
      };

  factory DailyTask.fromJson(Map<String, dynamic> json) => DailyTask(
        id: json['id'] as String,
        title: json['title'] as String,
        note: (json['note'] as String?) ?? '',
        repeatDaily: (json['repeatDaily'] as bool?) ?? true,
        dateKey: (json['dateKey'] as String?) ?? _todayDateKey(),
        lastCompletedDate: json['lastCompletedDate'] as String?,
      );
}

class DailyTodoNotifier extends StateNotifier<List<DailyTask>> {
  DailyTodoNotifier() : super(const []) {
    _restore();
  }

  static const _kPrefKey = 'fedcaretex_daily_todos_v1';

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_kPrefKey);
      if (raw != null) {
        final loaded = raw
            .map((e) => DailyTask.fromJson(jsonDecode(e) as Map<String, dynamic>))
            .where((t) => t.isVisibleToday)
            .toList();
        state = loaded;
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _kPrefKey,
        state.map((t) => jsonEncode(t.toJson())).toList(),
      );
    } catch (_) {}
  }

  void addTask({
    required String title,
    String note = '',
    required bool repeatDaily,
  }) {
    final task = DailyTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      note: note.trim(),
      repeatDaily: repeatDaily,
      dateKey: _todayDateKey(),
    );
    state = [task, ...state];
    _save();
  }

  void toggleComplete(String id) {
    final today = _todayDateKey();
    state = state.map((t) {
      if (t.id != id) return t;
      return t.isCompletedToday
          ? t.copyWith(clearCompleted: true)
          : t.copyWith(lastCompletedDate: today);
    }).toList();
    _save();
  }

  void removeTask(String id) {
    state = state.where((t) => t.id != id).toList();
    _save();
  }
}

final dailyTodoProvider =
    StateNotifierProvider<DailyTodoNotifier, List<DailyTask>>(
  (ref) => DailyTodoNotifier(),
);

/// Layar Catatan & To-Do Harian (Setiap Hari vs Hari Ini Saja).
class DailyTodoScreen extends ConsumerStatefulWidget {
  const DailyTodoScreen({super.key});

  @override
  ConsumerState<DailyTodoScreen> createState() => _DailyTodoScreenState();
}

class _DailyTodoScreenState extends ConsumerState<DailyTodoScreen> {
  int _filterIndex = 0; // 0 = Semua, 1 = Setiap Hari, 2 = Hari Ini Saja

  void _openAddSheet() {
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    int repeatIdx = 0; // 0 = Setiap Hari, 1 = Hari Ini Saja

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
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
                        color: AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Tambah Catatan / To-Do',
                      style: AppTypography.sectionTitle()),
                  const SizedBox(height: 4),
                  Text(
                    'Atur apakah kebiasaan ini diulang setiap hari atau hanya untuk hari ini.',
                    style: AppTypography.label(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 14),
                  AppSegmentedSwitch(
                    labels: const ['Setiap Hari', 'Hari Ini Saja'],
                    selectedIndex: repeatIdx,
                    onChanged: (i) => setSheetState(() => repeatIdx = i),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: titleCtrl,
                    label: 'Judul Aktivitas / Catatan',
                    hint: 'Contoh: Jalan kaki 30 menit, Cek gula puasa',
                    prefixIcon: AppIcons.edit,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: noteCtrl,
                    label: 'Catatan Tambahan (Opsional)',
                    hint: 'Detail target atau pengingat pribadi',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 18),
                  AppPrimaryButton(
                    label: 'Simpan ke Daftar',
                    leadingIcon: AppIcons.check,
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Masukkan judul aktivitas terlebih dahulu.'),
                          ),
                        );
                        return;
                      }
                      ref.read(dailyTodoProvider.notifier).addTask(
                            title: titleCtrl.text,
                            note: noteCtrl.text,
                            repeatDaily: repeatIdx == 0,
                          );
                      Navigator.of(sheetCtx).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allTasks =
        ref.watch(dailyTodoProvider).where((t) => t.isVisibleToday).toList();
    final filtered = allTasks.where((t) {
      if (_filterIndex == 1) return t.repeatDaily;
      if (_filterIndex == 2) return !t.repeatDaily;
      return true;
    }).toList();
    final doneCount = allTasks.where((t) => t.isCompletedToday).length;

    return PastelMeshScaffold(
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                if (Navigator.of(context).canPop()) ...[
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
                      Text('Catatan &', style: AppTypography.pageTitleLight()),
                      Text(
                        'To-Do Harian',
                        style: AppTypography.pageTitleBoldItalic(),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.add,
                  dark: true,
                  tooltip: 'Tambah tugas',
                  onPressed: _openAddSheet,
                ),
              ],
            ),
            const SizedBox(height: 16),

            ObsidianHeroCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progres Hari Ini',
                          style: AppTypography.label(
                            color: AppColors.textOnDarkMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$doneCount dari ${allTasks.length} tugas selesai',
                          style: AppTypography.kpiMedium(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  AppStatusBadge.done(
                    label: allTasks.isEmpty
                        ? '0%'
                        : '${((doneCount / allTasks.length) * 100).round()}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            AppSegmentedSwitch(
              labels: const ['Semua', 'Setiap Hari', 'Hari Ini'],
              selectedIndex: _filterIndex,
              onChanged: (i) => setState(() => _filterIndex = i),
            ),
            const SizedBox(height: 14),

            if (filtered.isEmpty)
              GlassCard(
                child: Column(
                  children: [
                    Text(
                      'Belum ada catatan atau target di kategori ini.',
                      style: AppTypography.cardTitle(),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tambahkan rutinitas harian (seperti jalan 30 menit atau kurangi minuman manis) agar progres Anda konsisten.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body(),
                    ),
                    const SizedBox(height: 14),
                    AppPrimaryButton(
                      label: 'Buat Catatan Pertama',
                      leadingIcon: AppIcons.add,
                      height: 46,
                      onPressed: _openAddSheet,
                    ),
                  ],
                ),
              )
            else
              ...filtered.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderRadius: 20,
                    onTap: () => ref
                        .read(dailyTodoProvider.notifier)
                        .toggleComplete(task.id),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: task.isCompletedToday
                                ? AppColors.obsidian
                                : AppColors.canvas,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Icon(
                            task.isCompletedToday
                                ? AppIcons.check
                                : AppIcons.calendar,
                            size: 17,
                            color: task.isCompletedToday
                                ? Colors.white
                                : AppColors.obsidian,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      task.title,
                                      style: AppTypography.cardTitle().copyWith(
                                        decoration: task.isCompletedToday
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: task.isCompletedToday
                                            ? AppColors.textMuted
                                            : AppColors.obsidian,
                                      ),
                                    ),
                                  ),
                                  AppStatusBadge.neutral(
                                    task.repeatDaily ? 'Setiap Hari' : 'Hari Ini',
                                  ),
                                ],
                              ),
                              if (task.note.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  task.note,
                                  style: AppTypography.label(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          icon: const Icon(
                            AppIcons.trash,
                            size: 18,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => ref
                              .read(dailyTodoProvider.notifier)
                              .removeTask(task.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
