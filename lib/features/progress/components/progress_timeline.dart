/// ====================================================================
/// File: progress_timeline.dart
/// --------------------------------------------------------------------
/// Komponen Timeline Riwayat Aktivitas & Skrining Pasien
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../medication/medication_screen.dart';

class ProgressTimeline extends StatelessWidget {
  final dynamic lastResult;
  final List<MedItem> meds;

  const ProgressTimeline({super.key, required this.lastResult, required this.meds});

  @override
  Widget build(BuildContext context) {
    final items = <_TimelineItem>[];

    if (lastResult != null) {
      items.add(_TimelineItem(
        'Skrining Risiko FL',
        'Skor: ${lastResult.riskScore.toStringAsFixed(0)}% (${lastResult.category})',
        'Tersimpan',
        lastResult.category == 'rendah' ? AppColors.success : AppColors.warning,
        Icons.analytics_rounded,
      ));
    } else {
      items.add(_TimelineItem(
        'Skrining Diabetes',
        'Belum melakukan skrining hari ini',
        '--:--',
        AppColors.info,
        Icons.analytics_outlined,
      ));
    }

    final takenMeds = meds.where((m) => m.isTaken).toList();
    if (takenMeds.isNotEmpty) {
      items.add(_TimelineItem(
        'Obat Diminum',
        '${takenMeds.first.name} (${takenMeds.first.dose})',
        takenMeds.first.time,
        AppColors.success,
        Icons.check_circle_outline_rounded,
      ));
    }

    items.add(_TimelineItem(
      'Aktivitas Fisik',
      'Target 30 menit jalan santai',
      '07:30',
      AppColors.info,
      Icons.directions_walk_rounded,
    ));

    return Column(
      children: items.asMap().entries.map((e) {
        final item = e.value;
        final isLast = e.key == items.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(item.icon, size: 18, color: item.color),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 36,
                    color: Colors.grey.withValues(alpha: 0.15),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.quicksand(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        item.time,
                        style: GoogleFonts.quicksand(
                          fontSize: 11,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.desc,
                    style: GoogleFonts.quicksand(
                      fontSize: 12,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

class _TimelineItem {
  final String title, desc, time;
  final Color color;
  final IconData icon;
  _TimelineItem(this.title, this.desc, this.time, this.color, this.icon);
}
