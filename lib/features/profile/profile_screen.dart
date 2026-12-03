import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import '../auth/auth_provider.dart';
import '../fl_sync/fl_sync_screen.dart';
import '../medication/medication_screen.dart';
import '../prediction/services/prediction_provider.dart';
import '../progress/progress_screen.dart';
import 'services/profile_provider.dart';

/// Layar Profil & Pengaturan Privasi (FedCaretex v5 — Pastel Glass × Obsidian).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'FC';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final auth = ref.watch(authProvider);
    final historyCount = ref.watch(predictionProvider).allHistory.length;

    return PastelMeshScaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            // ── Header Editorial ─────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profil', style: AppTypography.pageTitleLight()),
                      Text(
                        '& Privasi',
                        style: AppTypography.pageTitleBoldItalic(),
                      ),
                    ],
                  ),
                ),
                AppCircleIconButton(
                  icon: AppIcons.edit,
                  tooltip: 'Ubah profil',
                  onPressed: () => _showEditProfileSheet(context, ref, profile),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Kartu Identitas Pasien ───────────────────────
            ObsidianHeroCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          gradient: AppColors.iridescentGradient,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _initials(profile.name),
                            style: AppTypography.cardTitle(
                              color: AppColors.obsidian,
                            ).copyWith(fontSize: 18),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: AppTypography.sectionTitle(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              auth?.email ?? 'Mode Lokal Privat',
                              style: AppTypography.label(
                                color: AppColors.textOnDarkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _ProfileStat(label: 'Usia', value: '${profile.age} th'),
                      _ProfileStat(
                        label: 'BMI',
                        value: profile.bmi.toStringAsFixed(1),
                      ),
                      _ProfileStat(label: 'Riwayat', value: '$historyCount×'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Menu Fitur Utama ─────────────────────────────
            Text('Catatan Kesehatan', style: AppTypography.sectionTitle()),
            const SizedBox(height: 10),
            _MenuTile(
              icon: AppIcons.history,
              title: 'Riwayat & Perkembangan',
              subtitle: 'Grafik gula darah dan hasil skrining sebelumnya',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProgressScreen()),
              ),
            ),
            const SizedBox(height: 10),
            _MenuTile(
              icon: AppIcons.pill,
              title: 'Jadwal Minum Obat',
              subtitle: 'Kelola pengingat obat dan suplemen harian',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MedicationScreen()),
              ),
            ),
            const SizedBox(height: 10),
            _MenuTile(
              icon: AppIcons.shieldCheck,
              title: 'Privasi & Pembaruan Model',
              subtitle:
                  'Bantu tingkatkan akurasi tanpa mengirim data mentah Anda',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const FlSyncScreen()),
              ),
            ),
            const SizedBox(height: 10),
            _MenuTile(
              icon: AppIcons.sliders,
              title: 'Pengaturan Server (Wi-Fi / VPS)',
              subtitle: 'Atur alamat server AI & Open Wearables lalu tes koneksi',
              onTap: () => ServerSettingsSheet.show(context),
            ),
            const SizedBox(height: 16),

            // ── Preferensi Privasi Cepat ─────────────────────
            GlassCard(
              child: Row(
                children: [
                  const Icon(
                    AppIcons.lock,
                    size: 20,
                    color: AppColors.obsidian,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bantu Tingkatkan Model (Privat)',
                          style: AppTypography.cardTitle(),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Data medis tetap di HP Anda; hanya ringkasan aman yang dibagikan.',
                          style: AppTypography.label(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  AppToggleSwitch(
                    value: profile.isFlParticipant,
                    onChanged: (v) => ref
                        .read(profileProvider.notifier)
                        .toggleFlParticipation(v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Tombol Aksi Akun ─────────────────────────────
            AppSecondaryButton(
              label: 'Ubah Data Profil',
              leadingIcon: AppIcons.edit,
              onPressed: () => _showEditProfileSheet(context, ref, profile),
            ),
            const SizedBox(height: 10),
            AppDangerButton(
              label: 'Keluar dari Akun',
              leadingIcon: AppIcons.logOut,
              onPressed: () => ref.read(authProvider.notifier).logout(),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    PatientProfile profile,
  ) {
    final nameCtrl = TextEditingController(text: profile.name);
    final ageCtrl = TextEditingController(text: profile.age.toString());
    final heightCtrl = TextEditingController(text: profile.height.toInt().toString());
    final weightCtrl = TextEditingController(text: profile.weight.toInt().toString());
    String selectedGender = profile.gender;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            decoration: const BoxDecoration(
              color: AppColors.canvas,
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
                        color: AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Ubah Data Profil', style: AppTypography.sectionTitle()),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: nameCtrl,
                    label: 'Nama Lengkap',
                    prefixIcon: AppIcons.user,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: ageCtrl,
                          label: 'Usia',
                          suffixText: 'th',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppDropdownField<String>(
                          label: 'Jenis Kelamin',
                          sheetTitle: 'Pilih Jenis Kelamin',
                          value: selectedGender,
                          options: const [
                            AppDropdownOption(
                              value: 'Laki-laki',
                              label: 'Laki-laki',
                            ),
                            AppDropdownOption(
                              value: 'Perempuan',
                              label: 'Perempuan',
                            ),
                          ],
                          onChanged: (v) =>
                              setSheetState(() => selectedGender = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: heightCtrl,
                          label: 'Tinggi Badan',
                          suffixText: 'cm',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: weightCtrl,
                          label: 'Berat Badan',
                          suffixText: 'kg',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppPrimaryButton(
                    label: 'Simpan Perubahan',
                    leadingIcon: AppIcons.check,
                    onPressed: () {
                      ref.read(profileProvider.notifier).updateProfile(
                            name: nameCtrl.text.trim().isNotEmpty
                                ? nameCtrl.text.trim()
                                : profile.name,
                            age: int.tryParse(ageCtrl.text.trim()) ??
                                profile.age,
                            gender: selectedGender,
                            height: double.tryParse(heightCtrl.text.trim()) ??
                                profile.height,
                            weight: double.tryParse(weightCtrl.text.trim()) ??
                                profile.weight,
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
}

class _ProfileStat extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(value, style: AppTypography.cardTitle(color: Colors.white)),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.microBadge(color: AppColors.textOnDarkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      borderRadius: 20,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Icon(icon, size: 18, color: AppColors.obsidian),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.cardTitle()),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.label(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const Icon(
            AppIcons.chevronRight,
            size: 18,
            color: AppColors.obsidian,
          ),
        ],
      ),
    );
  }
}
