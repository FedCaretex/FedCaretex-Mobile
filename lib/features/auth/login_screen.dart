import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/ui_kit/ui_kit.dart';
import 'auth_provider.dart';

/// Layar Masuk & Daftar Mode Rilis FedCaretex (tanpa Mode Tamu / demo).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  int _modeIndex = 0; // 0 = Masuk Akun, 1 = Daftar Baru
  bool _loading = false;
  bool _oauthLoading = false;
  String? _error;

  bool get _isRegister => _modeIndex == 1;

  Future<void> _handleOAuth(Future<void> Function() action) async {
    setState(() {
      _oauthLoading = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(
        () => _error =
            'Login cepat gagal ($e). Pastikan Google Play Services aktif dan server ${ApiConfig.baseUrl} terjangkau.',
      );
    } finally {
      if (mounted) setState(() => _oauthLoading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (_isRegister && _name.text.trim().isEmpty) {
      setState(() => _error = 'Masukkan nama lengkap Anda terlebih dahulu.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Masukkan alamat email yang valid.');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Kata sandi minimal 6 karakter.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isRegister) {
        await ref.read(authProvider.notifier).register(
              _name.text.trim(),
              email,
              pass,
            );
      } else {
        await ref.read(authProvider.notifier).login(email, pass);
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(
        () => _error =
            'Tidak dapat terhubung ke ${ApiConfig.baseUrl}. Periksa Wi-Fi atau ketuk ikon Pengaturan Server di pojok kanan atas.',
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
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Brand Header + Tombol Pengaturan Server ─────
              FadeInUp(
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 48,
                        height: 48,
                        errorBuilder: (_, __, ___) => Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.obsidian,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            AppIcons.sparkles,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('FedCaretex', style: AppTypography.cardTitle()),
                          Text(
                            'Skrining Risiko Diabetes Privat',
                            style:
                                AppTypography.label(color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    AppCircleIconButton(
                      icon: AppIcons.sliders,
                      tooltip: 'Pengaturan Server',
                      onPressed: () async {
                        await ServerSettingsSheet.show(context);
                        if (mounted) setState(() {});
                      },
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
                      _isRegister ? 'Buat akun' : 'Selamat datang',
                      style: AppTypography.pageTitleLight(),
                    ),
                    Text(
                      _isRegister ? 'kesehatan Anda.' : 'kembali.',
                      style: AppTypography.pageTitleBoldItalic(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Pantau risiko diabetes berbasis 8 indikator klinis dengan penjelasan SHAP yang transparan dan privasi di perangkat.',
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
                          hint: 'Masukkan nama lengkap Anda',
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
                        hint: 'Minimal 6 karakter',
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
                        label: _isRegister ? 'Daftar & Masuk' : 'Masuk',
                        trailingIcon: AppIcons.arrowRight,
                        isLoading: _loading,
                        onPressed: _oauthLoading ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Pemisah & Masuk Cepat Google / Apple ───────
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.borderSubtle)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'atau masuk cepat',
                      style: AppTypography.label(color: AppColors.textMuted),
                    ),
                  ),
                  const Expanded(child: Divider(color: AppColors.borderSubtle)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Google',
                      leadingIcon: Icons.g_mobiledata_rounded,
                      isLoading: _oauthLoading,
                      onPressed: _loading
                          ? null
                          : () => _handleOAuth(
                                () => ref
                                    .read(authProvider.notifier)
                                    .signInWithGoogle(),
                              ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Apple',
                      leadingIcon: Icons.apple_rounded,
                      isLoading: _oauthLoading,
                      onPressed: _loading
                          ? null
                          : () => _handleOAuth(
                                () => ref
                                    .read(authProvider.notifier)
                                    .signInWithApple(),
                              ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Center(
                child: Text(
                  'Server aktif: ${ApiConfig.baseUrl}',
                  textAlign: TextAlign.center,
                  style: AppTypography.microBadge(color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 6),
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
