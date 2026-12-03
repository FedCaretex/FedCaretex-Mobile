import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Sistem Tipografi Editorial FedCaretex v5.
/// Menggunakan Inter Light + Bold Italic untuk hirarki editorial yang bersih
/// dan angka tabular untuk nilai klinis (gula darah, BMI, HbA1c, skor risiko).
class AppTypography {
  AppTypography._();

  static TextStyle pageTitleLight({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w300,
        height: 1.15,
        letterSpacing: -0.6,
        color: color,
      );

  static TextStyle pageTitleBoldItalic({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        fontStyle: FontStyle.italic,
        height: 1.15,
        letterSpacing: -0.6,
        color: color,
      );

  static TextStyle sectionTitle({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle cardTitle({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.15,
        color: color,
      );

  static TextStyle kpiHero({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.05,
        letterSpacing: -1.0,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle kpiMedium({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -0.4,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle body({Color color = AppColors.textSecondary}) =>
      GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  static TextStyle label({Color color = AppColors.textSecondary}) =>
      GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: color,
      );

  static TextStyle microBadge({Color color = AppColors.textPrimary}) =>
      GoogleFonts.inter(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle button({Color color = Colors.white}) => GoogleFonts.inter(
        fontSize: 14.5,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: color,
      );
}
