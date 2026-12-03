import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/widgets/ui_kit/ui_kit.dart';
import 'auth_provider.dart';

/// Layar Masuk & Daftar FedCaretex v5 (Pastel Glass × Obsidian).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController(text: 'demo@fedcaretex.ai');
  final _password = TextEditingController(text: 'demo123');

  int _modeIndex = 0; // 0 = Masuk Akun, 1 = Daftar Baru
  bool _loading = false;
  String? _error;

  bool get _isRegister => _modeIndex == 1;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isRegister) {
        if (_name.text.trim().isEmpty) {
          setState(() {
            _loading = false;
            _error = 'Masukkan nama lengkap Anda terlebih dahulu.';
          });
          return;
        }
        await ref.read(authProvider.notifier).register(
              _name.text.trim(),
              _email.text.trim(),
              _password.text,
            );
      } else {
        await ref.read(authProvider.notifier).login(
              _email.text.trim(),
              _password.text,
            );
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(
        () => _error =
            'Belum dapat terhubung ke server. Anda tetap bisa mencoba lewat Mode Tamu.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PastelMeshScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Brand Badge Monokrom ──────────────────────
              FadeInUp(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.obsidian,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        AppIcons.heartPulse,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('FedCaretex', style: AppTypography.cardTitle()),
                        Text(
                          'Skrining Risiko Diabetes Privat',
                          style: AppTypography.label(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Editorial Heading ─────────────────────────
              FadeInUp(
                delay: const Duration(milliseconds: 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isRegister ? 'Mulai pantau' : 'Selamat datang',
                      style: AppTypography.pageTitleLight(),
                    ),
                    Text(
                      _isRegister ? 'kesehatan Anda' : 'kembali.',
                      style: AppTypography.pageTitleBoldItalic(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Cek risiko pradiabetes dengan penjelasan yang jelas. Data kesehatan Anda diproses secara privat langsung di perangkat.',
                      style: AppTypography.body(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Segmented Switch (Masuk | Daftar) ─────────
              FadeInUp(
                delay: const Duration(milliseconds: 110),
                child: AppSegmentedSwitch(
                  labels: const ['Masuk Akun', 'Daftar Baru'],
                  selectedIndex: _modeIndex,
                  onChanged: (i) => setState(() {
                    _modeIndex = i;
                    _error = null;
                  }),
                ),
              ),
              const SizedBox(height: 16),

              // ── Form Card ─────────────────────────────────
              FadeInUp(
                delay: const Duration(milliseconds: 150),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isRegister) ...[
                        AppTextField(
                          controller: _name,
                          label: 'Nama Lengkap',
                          hint: 'Contoh: Nuril Anwar',
                          prefixIcon: AppIcons.user,
                        ),
                        const SizedBox(height: 14),
                      ],
                      AppTextField(
                        controller: _email,
                        label: 'Email',
                        hint: 'nama@email.com',
                        prefixIcon: AppIcons.mail,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _password,
                        label: 'Kata Sandi',
                        hint: 'Masukkan kata sandi',
                        prefixIcon: AppIcons.lock,
                        obscureText: true,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.dangerBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            _error!,
                            style: AppTypography.label(color: AppColors.danger),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      AppPrimaryButton(
                        label: _isRegister ? 'Buat Akun' : 'Masuk',
                        trailingIcon: AppIcons.arrowRight,
                        isLoading: _loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // ── Mode Tamu (Offline / Tanpa Server) ────────
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: AppSecondaryButton(
                  label: 'Lanjutkan Mode Tamu',
                  leadingIcon: AppIcons.shieldCheck,
                  onPressed: _loading
                      ? null
                      : () => ref.read(authProvider.notifier).enterGuest(),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Hasil skrining bersifat edukatif, bukan diagnosis medis resmi.',
                  textAlign: TextAlign.center,
                  style: AppTypography.label(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
