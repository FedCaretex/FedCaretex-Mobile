import 'dart:ui';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import 'app_motion.dart';

/// Scaffold dasar FedCaretex v5 dengan latar Soft Pastel Mesh
/// (#FAFAFC + ambient Lime, Lavender, Peach orbs).
class PastelMeshScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool extendBody;

  const PastelMeshScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.extendBody = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      extendBody: extendBody,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Stack(
        children: [
          // Ambient pastel mesh blobs (ringan & tidak mengganggu keterbacaan)
          Positioned(
            top: -80,
            right: -60,
            child: _MeshOrb(
              size: 260,
              color: AppColors.meshLime.withValues(alpha: 0.72),
            ),
          ),
          Positioned(
            top: 120,
            left: -90,
            child: _MeshOrb(
              size: 240,
              color: AppColors.meshLavender.withValues(alpha: 0.42),
            ),
          ),
          Positioned(
            bottom: 80,
            right: -70,
            child: _MeshOrb(
              size: 240,
              color: AppColors.meshPeach.withValues(alpha: 0.58),
            ),
          ),
          // Konten layar
          Positioned.fill(child: body),
        ],
      ),
    );
  }
}

class _MeshOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _MeshOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 52, sigmaY: 52),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Kartu Frosted Glass Putih — kontainer standar untuk metrik, form, dan daftar.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 24,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.glassWhite,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? AppColors.borderSubtle.withValues(alpha: 0.9),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.obsidian.withValues(alpha: 0.035),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

    if (onTap != null) {
      return AppTapScale(onTap: onTap, child: card);
    }
    return card;
  }
}

/// Kartu Hero Obsidian (#0B0D12 → #1B1E28) — penekanan utama pada layar
/// (Status Risiko Terakhir, Sinkronisasi Alat, Ringkasan Privasi).
class ObsidianHeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const ObsidianHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 28,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        gradient: AppColors.obsidianGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.obsidian.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );

    if (onTap != null) {
      return AppTapScale(onTap: onTap, child: card);
    }
    return card;
  }
}
