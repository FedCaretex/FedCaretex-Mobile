import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/widgets/app_navbar.dart';
import 'dashboard/dashboard_screen.dart';
import 'prediction/prediction_screen.dart';
import 'profile/profile_screen.dart';
import 'wearables/wearables_screen.dart';

/// Provider indeks tab aktif pada Floating Obsidian Dock (4 tab utama):
/// 0: Beranda | 1: Cek | 2: Alat | 3: Profil
class NavNotifier extends StateNotifier<int> {
  NavNotifier() : super(0) {
    _restoreTab();
  }

  static const _kPrefNavTab = 'fedcaretex_active_tab_v2';

  Future<void> _restoreTab() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTab = prefs.getInt(_kPrefNavTab);
      if (savedTab != null && savedTab >= 0 && savedTab <= 3) {
        state = savedTab;
      }
    } catch (_) {}
  }

  void setIndex(int i) {
    final clamped = i.clamp(0, 3);
    state = clamped;
    _saveTab(clamped);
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

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  late final PageController _pageController;

  static const _screens = [
    DashboardScreen(),
    PredictionScreen(),
    WearablesScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(bottomNavIndexProvider).clamp(0, 3);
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
    _pageController.animateToPage(
      targetIndex,
      duration: Duration(milliseconds: 280 + (distance * 50)),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(bottomNavIndexProvider, (previous, next) {
      if (previous != next) {
        _animateTo(next, previous);
      }
    });

    final currentIndex = ref.watch(bottomNavIndexProvider).clamp(0, 3);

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
