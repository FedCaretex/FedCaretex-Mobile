import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_typography.dart';

/// Floating Obsidian Bottom Navigation Dock (FigCraft v5 — 4 Tab Utama):
/// 0: Beranda | 1: Cek | 2: Alat | 3: Profil
class AppNavbar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _tabs = [
    _DockTab(
      label: 'Beranda',
      icon: AppIcons.home,
      activeIcon: AppIcons.homeActive,
    ),
    _DockTab(
      label: 'Cek',
      icon: AppIcons.sparkles,
      activeIcon: AppIcons.sparklesActive,
    ),
    _DockTab(
      label: 'Alat',
      icon: AppIcons.watch,
      activeIcon: AppIcons.watchActive,
    ),
    _DockTab(
      label: 'Profil',
      icon: AppIcons.user,
      activeIcon: AppIcons.userActive,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset > 0 ? bottomInset + 6 : 16),
      child: Center(
        heightFactor: 1,
        child: Container(
          height: 64,
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.obsidian,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: AppColors.obsidian.withValues(alpha: 0.28),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: List.generate(_tabs.length, (index) {
              final tab = _tabs[index];
              final active = index == currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: active ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          active ? tab.activeIcon : tab.icon,
                          size: 20,
                          color: active
                              ? AppColors.obsidian
                              : Colors.white.withValues(alpha: 0.72),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tab.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.microBadge(
                            color: active
                                ? AppColors.obsidian
                                : Colors.white.withValues(alpha: 0.72),
                          ).copyWith(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DockTab {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _DockTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
