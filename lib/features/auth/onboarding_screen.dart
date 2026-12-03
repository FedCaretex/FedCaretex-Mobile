import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/widgets/ui_kit/ui_kit.dart';
import 'login_screen.dart';

/// Layar Onboarding FedCaretex v5 (3 slide editorial dengan animasi breathing halo,
/// floating privacy card, dan staggered pill reveal).
class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onFinished;

  const OnboardingScreen({super.key, this.onFinished});

  static const prefKey = 'fedcaretex_onboarding_seen_v1';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageCtrl = PageController();
  late final AnimationController _ambientCtrl;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(OnboardingScreen.prefKey, true);
    if (!mounted) return;
    if (widget.onFinished != null) {
      widget.onFinished!();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 380),
          pageBuilder: (_, __, ___) => const LoginScreen(),
          transitionsBuilder: (_, anim, __, child) => FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
            child: child,
          ),
        ),
      );
    }
  }

  void _next() {
    if (_index < 2) {
      _pageCtrl.animateToPage(
        _index + 1,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PastelMeshScaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar (Brand + Lewati) ────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: Row(
                children: [
                  Text('FedCaretex', style: AppTypography.cardTitle()),
                  const Spacer(),
                  if (_index < 2)
                    TextButton(
                      onPressed: _complete,
                      child: Text(
                        'Lewati',
                        style: AppTypography.label(color: AppColors.textSecondary)
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
            ),

            // ── PageView 3 Slide Beranimasi ─────────────────
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _SlideOneLogo(ambient: _ambientCtrl),
                  _SlideTwoPrivacy(ambient: _ambientCtrl),
                  _SlideThreeRoutine(ambient: _ambientCtrl),
                ],
              ),
            ),

            // ── Indicator Pill + CTA ────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.obsidian
                              : AppColors.borderSubtle,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),
                  _index == 2
                      ? AppIridescentButton(
                          label: 'Mulai Sekarang',
                          trailingIcon: AppIcons.arrowRight,
                          height: 54,
                          onPressed: _complete,
                        )
                      : AppPrimaryButton(
                          label: 'Lanjut',
                          trailingIcon: AppIcons.arrowRight,
                          height: 54,
                          onPressed: _next,
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideOneLogo extends StatelessWidget {
  final Animation<double> ambient;

  const _SlideOneLogo({required this.ambient});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: ambient,
            builder: (_, child) {
              final pulse = 1.0 + (ambient.value * 0.06);
              final haloAlpha = 0.28 + (ambient.value * 0.22);
              return Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: pulse * 1.18,
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.meshLavender.withValues(alpha: haloAlpha),
                            AppColors.meshLime.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Transform.scale(scale: pulse, child: child),
                ],
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(80),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 156,
                height: 156,
              ),
            ),
          ),
          const SizedBox(height: 36),
          Text(
            'Deteksi Dini',
            textAlign: TextAlign.center,
            style: AppTypography.pageTitleLight().copyWith(fontSize: 30),
          ),
          Text(
            'Risiko Diabetes.',
            textAlign: TextAlign.center,
            style: AppTypography.pageTitleBoldItalic().copyWith(fontSize: 30),
          ),
          const SizedBox(height: 14),
          Text(
            'Analisis 8 indikator klinis dengan penjelasan SHAP yang transparan serta simulasi perubahan gaya hidup secara langsung.',
            textAlign: TextAlign.center,
            style: AppTypography.body(),
          ),
        ],
      ),
    );
  }
}

class _SlideTwoPrivacy extends StatelessWidget {
  final Animation<double> ambient;

  const _SlideTwoPrivacy({required this.ambient});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: ambient,
            builder: (_, child) {
              final dy = math.sin(ambient.value * math.pi) * -8;
              return Transform.translate(offset: Offset(0, dy), child: child);
            },
            child: ObsidianHeroCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: const BoxDecoration(
                      gradient: AppColors.iridescentGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      AppIcons.shieldCheck,
                      size: 26,
                      color: AppColors.obsidian,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Privasi Terjaga di Perangkat',
                    style: AppTypography.cardTitle(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Federated Learning + Differential Privacy menjaga catatan medis mentah tetap di HP Anda.',
                    textAlign: TextAlign.center,
                    style: AppTypography.label(color: AppColors.textOnDarkMuted),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Data Medis Anda',
            textAlign: TextAlign.center,
            style: AppTypography.pageTitleLight().copyWith(fontSize: 30),
          ),
          Text(
            'Tetap Milik Anda.',
            textAlign: TextAlign.center,
            style: AppTypography.pageTitleBoldItalic().copyWith(fontSize: 30),
          ),
          const SizedBox(height: 14),
          Text(
            'Anda bebas memproses skrining langsung di perangkat atau lewat server dengan keamanan terverifikasi.',
            textAlign: TextAlign.center,
            style: AppTypography.body(),
          ),
        ],
      ),
    );
  }
}

class _SlideThreeRoutine extends StatelessWidget {
  final Animation<double> ambient;

  const _SlideThreeRoutine({required this.ambient});

  @override
  Widget build(BuildContext context) {
    final items = const [
      (AppIcons.watch, 'Sinkronisasi Open Wearables', 'BMI, gula darah, jantung & tidur'),
      (AppIcons.pill, 'Jadwal Obat Konsisten', 'Pengingat 24 jam yang teratur tiap hari'),
      (AppIcons.edit, 'To-Do & Pola Makan', 'Target harian + saran makan PERKENI'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ...List.generate(items.length, (i) {
            final (icon, title, sub) = items[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FadeInUp(
                delay: Duration(milliseconds: 90 * i),
                child: GlassCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 20,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppColors.obsidian,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 18, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: AppTypography.cardTitle()),
                            Text(
                              sub,
                              style: AppTypography.label(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          Text(
            'Satu Tempat untuk',
            textAlign: TextAlign.center,
            style: AppTypography.pageTitleLight().copyWith(fontSize: 30),
          ),
          Text(
            'Rutinitas Sehat.',
            textAlign: TextAlign.center,
            style: AppTypography.pageTitleBoldItalic().copyWith(fontSize: 30),
          ),
        ],
      ),
    );
  }
}
