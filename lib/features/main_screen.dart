/// ====================================================================
/// File: main_screen.dart
/// --------------------------------------------------------------------
/// MainScreen - Hub navigasi utama FedCaretex AI
///
/// Sinkronisasi mulus PageController dengan StateNotifier Riverpod,
/// didukung persistensi sesi SharedPreferences dan animasi transisi.
/// ====================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard/dashboard_screen.dart';
import 'medication/medication_screen.dart';
import 'progress/progress_screen.dart';
import 'prediction/prediction_screen.dart';
import 'fl_sync/fl_sync_screen.dart';
import '../core/widgets/app_navbar.dart';

// ── Provider ────────────────────────────────────────────────
class NavNotifier extends StateNotifier<int> {
  NavNotifier() : super(0) {
    _restoreTab();
  }

  static const _kPrefNavTab = 'fedcaretex_active_tab_v1';

  Future<void> _restoreTab() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTab = prefs.getInt(_kPrefNavTab);
      if (savedTab != null && savedTab >= 0 && savedTab <= 4) {
        state = savedTab;
      }
    } catch (_) {}
  }

  void setIndex(int i) {
    state = i;
    _saveTab(i);
  }

  Future<void> _saveTab(int i) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_kPrefNavTab, i);
    } catch (_) {}
  }
}

final bottomNavIndexProvider = StateNotifierProvider<NavNotifier, int>(
  (ref) => NavNotifier(),
);

// ── MainScreen ──────────────────────────────────────────────
class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  late final PageController _pageController;

  static const _screens = [
    DashboardScreen(),
    ProgressScreen(),
    MedicationScreen(),
    FlSyncScreen(),
    PredictionScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(bottomNavIndexProvider);
    _pageController = PageController(initialPage: initial);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateTo(int targetIndex, int? fromIndex) {
    if (!_pageController.hasClients) return;
    final current = fromIndex ?? _pageController.page?.round() ?? 0;
    if (current == targetIndex) return;

    final distance = (targetIndex - current).abs();
    final duration = Duration(milliseconds: 320 + (distance * 60));

    _pageController.animateToPage(
      targetIndex,
      duration: duration,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dengarkan perubahan index dari mana pun (navbar bawah atau tombol-tombol di dalam halaman)
    ref.listen<int>(bottomNavIndexProvider, (previous, next) {
      if (previous != next) {
        _animateTo(next, previous);
      }
    });

    final currentIndex = ref.watch(bottomNavIndexProvider);

    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: AppNavbar(
        currentIndex: currentIndex,
        onTap: (targetIndex) {
          ref.read(bottomNavIndexProvider.notifier).setIndex(targetIndex);
        },
      ),
    );
  }
}
