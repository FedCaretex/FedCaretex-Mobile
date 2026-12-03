import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../theme/app_typography.dart';

/// Badge status semantik FedCaretex (Risiko Rendah/Sedang/Tinggi, Otomatis, Mode Alat).
class AppStatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const AppStatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  factory AppStatusBadge.risk(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('tinggi')) {
      return const AppStatusBadge(
        label: 'Risiko Tinggi',
        backgroundColor: AppColors.riskHighBg,
        textColor: AppColors.riskHigh,
      );
    }
    if (lower.contains('sedang')) {
      return const AppStatusBadge(
        label: 'Risiko Sedang',
        backgroundColor: AppColors.riskMediumBg,
        textColor: AppColors.riskMedium,
      );
    }
    return const AppStatusBadge(
      label: 'Risiko Rendah',
      backgroundColor: AppColors.riskLowBg,
      textColor: AppColors.riskLow,
    );
  }

  const AppStatusBadge.autoFill({super.key})
      : label = 'Otomatis ✓',
        backgroundColor = AppColors.meshLime,
        textColor = AppColors.obsidian;

  const AppStatusBadge.done({super.key, this.label = 'Aktif'})
      : backgroundColor = AppColors.riskLowBg,
        textColor = AppColors.riskLow;

  factory AppStatusBadge.deviceMode(String modeLabel) => AppStatusBadge(
        label: modeLabel,
        backgroundColor: AppColors.canvas,
        textColor: AppColors.textSecondary,
      );

  factory AppStatusBadge.neutral(String label) => AppStatusBadge(
        label: label,
        backgroundColor: AppColors.borderSubtle,
        textColor: AppColors.obsidian,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.microBadge(color: textColor),
      ),
    );
  }
}
