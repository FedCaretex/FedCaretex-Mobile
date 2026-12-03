import 'package:flutter/material.dart';

/// Palet warna resmi FedCaretex v5 (Pastel Glass × Obsidian).
/// Selaras dengan DESIGN.md & FigCraft v5 UI Kit.
class AppColors {
  AppColors._();

  // ── Canvas & Surface ────────────────────────────────────────
  static const Color canvas = Color(0xFFFAFAFC);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color glassWhite = Color(0xD9FFFFFF); // 85% white
  static const Color glassSoft = Color(0xB3FFFFFF); // 70% white

  // ── Obsidian Dark Anchor ────────────────────────────────────
  static const Color obsidian = Color(0xFF0B0D12);
  static const Color obsidian2 = Color(0xFF1B1E28);
  static const Color obsidianSoft = Color(0xFF262A36);

  // ── Ambient Pastel Mesh Blobs ───────────────────────────────
  static const Color meshLime = Color(0xFFE6F4C3);
  static const Color meshLavender = Color(0xFFC7B8FF);
  static const Color meshPeach = Color(0xFFFDE0CC);
  static const Color meshPink = Color(0xFFF9D8E6);

  // ── Iridescent CTA Gradient ─────────────────────────────────
  static const LinearGradient iridescentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF9D8E6),
      Color(0xFFD9C8FF),
      Color(0xFFEEF5B8),
    ],
  );

  static const LinearGradient obsidianGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      obsidian,
      obsidian2,
    ],
  );

  // ── Text & Borders ──────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0B0D12);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted = Color(0xFF8C92A4);
  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textOnDarkMuted = Color(0xFFA0A6B8);
  static const Color borderSubtle = Color(0xFFE8EBF2);
  static const Color borderGlass = Color(0xFFFFFFFF);

  // ── Semantic Risk & Status ──────────────────────────────────
  static const Color riskLow = Color(0xFF15803D);
  static const Color riskLowBg = Color(0xFFDCFCE7);

  static const Color riskMedium = Color(0xFFB45309);
  static const Color riskMediumBg = Color(0xFFFEF3C7);

  static const Color riskHigh = Color(0xFFB91C1C);
  static const Color riskHighBg = Color(0xFFFEE2E2);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);

  // ── Legacy Aliases (kompatibilitas modul lama selama migrasi) ─
  static const Color primary = obsidian;
  static const Color backgroundLight = canvas;
  static const Color backgroundDark = obsidian;
  static const Color surfaceLight = surfaceWhite;
  static const Color textPrimaryLight = textPrimary;
  static const Color textSecondaryLight = textSecondary;
  static const Color cardIndigo = Color(0xFFEDE9FE);
  static const Color cardPeach = meshPeach;
  static const Color cardMint = meshLime;
  static const Color cardCoral = meshPink;
  static const Color cardBlue = Color(0xFFE0F2FE);
}
