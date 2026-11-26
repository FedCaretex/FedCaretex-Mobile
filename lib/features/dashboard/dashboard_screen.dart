/// ====================================================================
/// File: dashboard_screen.dart
/// --------------------------------------------------------------------
/// Hub Utama Dashboard Pasien FedCaretex AI
/// Bersih, modular, dan terhubung ke modul-modul wellness interaktif.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/fade_in.dart';
import '../main_screen.dart';
import '../prediction/services/prediction_provider.dart';
import '../profile/profile_screen.dart';
import '../profile/services/profile_provider.dart';
import '../wellness_details/activity/activity_detail_screen.dart';
import '../wellness_details/bmi/bmi_detail_screen.dart';
import '../wellness_details/cardio/cardio_detail_screen.dart';
import '../wellness_details/sleep/sleep_detail_screen.dart';
import 'components/bento_square_card.dart';
import 'components/global_search_sheet.dart';
import 'components/medication_preview_card.dart';
import 'components/notification_center_sheet.dart';
import 'components/profile_header.dart';
import 'components/progress_hero_card.dart';
import 'components/today_summary_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final predState = ref.watch(predictionProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              FadeInUp(
                child: ProfileHeader(
                  userName: profile.name,
                  onAvatarTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  onSearchTap: () => GlobalSearchSheet.show(context),
                  onNotificationTap: () => NotificationCenterSheet.show(context),
                ),
              ),
              const SizedBox(height: 20),
              FadeInUp(
                delay: const Duration(milliseconds: 80),
                child: TodaySummaryCard(
                  predState: predState,
                  onSeeProgress: () =>
                      ref.read(bottomNavIndexProvider.notifier).setIndex(1),
                  onStartScreening: () =>
                      ref.read(bottomNavIndexProvider.notifier).setIndex(4),
                ),
              ),
              const SizedBox(height: 16),
              FadeScaleIn(
                delay: const Duration(milliseconds: 140),
                child: ProgressHeroCard(
                  predState: predState,
                  onCheck: () =>
                      ref.read(bottomNavIndexProvider.notifier).setIndex(4),
                ),
              ),
              const SizedBox(height: 16),
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Row(
                  children: [
                    Expanded(
                      child: BentoSquareCard(
                        title: 'Olahraga',
                        description: 'Aktivitas fisik\n& kebugaran',
                        backgroundColor: AppColors.cardPeach,
                        icon: Icons.directions_run_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ActivityDetailScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BentoSquareCard(
                        title: 'Jantung',
                        description: 'Kesehatan vaskular\n& sirkulasi',
                        backgroundColor: AppColors.cardIndigo,
                        icon: Icons.favorite_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CardioDetailScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FadeInUp(
                delay: const Duration(milliseconds: 260),
                child: Row(
                  children: [
                    Expanded(
                      child: BentoSquareCard(
                        title: 'Tidur',
                        description: 'Regulasi hormon\n& glukosa',
                        backgroundColor: AppColors.cardMint,
                        icon: Icons.bedtime_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SleepDetailScreen()),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: BentoSquareCard(
                        title: 'BMI & Gula',
                        description: 'Hitung indeks &\nrisiko metabolik',
                        backgroundColor: AppColors.cardCoral,
                        icon: Icons.monitor_weight_rounded,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BmiDetailScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FadeInUp(
                delay: const Duration(milliseconds: 320),
                child: Text(
                  'Pengingat obat hari ini',
                  style: GoogleFonts.quicksand(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FadeInUp(
                delay: const Duration(milliseconds: 360),
                child: MedicationPreviewCard(
                  onOpen: () =>
                      ref.read(bottomNavIndexProvider.notifier).setIndex(2),
                ),
              ),
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }
}
