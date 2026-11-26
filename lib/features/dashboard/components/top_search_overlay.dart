import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../main_screen.dart';
import 'global_search_sheet.dart';

class TopSearchOverlay extends ConsumerStatefulWidget {
  final VoidCallback onClose;
  const TopSearchOverlay({super.key, required this.onClose});

  /// Menampilkan TopSearchOverlay sebagai dialog animasi drop-down dari atas
  static Future<void> show(BuildContext context) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'TopSearch',
      barrierColor: Colors.transparent,
      pageBuilder: (ctx, anim1, anim2) => TopSearchOverlay(
        onClose: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  @override
  ConsumerState<TopSearchOverlay> createState() => _TopSearchOverlayState();
}

class _TopSearchOverlayState extends ConsumerState<TopSearchOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _expandAnimation;
  late final Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String _selectedCategory = 'Semua';

  final List<String> _categories = [
    'Semua',
    'Fitur',
    'Klinis',
    'Obat',
    'Edukasi',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _expandAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeInCubic,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleClose() async {
    await _animController.reverse();
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final searchResults = GlobalSearchSheet.allItems.where((item) {
      final matchCategory = _selectedCategory == "Semua" ||
          _selectedCategory == "All" ||
          item.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          (item.detailInfo?.toLowerCase().contains(q) ?? false);
      return matchQuery && matchCategory;
    }).toList();

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // Background Backdrop Filter & Dismiss Area
          GestureDetector(
            onTap: _handleClose,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  color: Colors.black.withValues(alpha: isDark ? 0.6 : 0.35),
                ),
              ),
            ),
          ),

          // Sliding / Expanding Search Card
          SafeArea(
            child: SizeTransition(
              sizeFactor: _expandAnimation,
              axisAlignment: -1.0,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.75,
                ),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E2130) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F46E5).withValues(alpha: 0.18),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Search Bar Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: AppColors.navHomeGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.search_rounded,
                                color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              autofocus: true,
                              onChanged: (val) => setState(() => _query = val),
                              style: GoogleFonts.quicksand(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF1E293B),
                              ),
                              decoration: InputDecoration(
                                hintText: "Cari fitur, obat, status klinis...",
                                hintStyle: GoogleFonts.quicksand(
                                  color: const Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w500,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = "");
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            ),
                          IconButton(
                            onPressed: _handleClose,
                            icon: const Icon(Icons.arrow_drop_up_rounded),
                            tooltip: "Tutup",
                          ),
                        ],
                      ),
                    ),

                    // Category Chips Filter
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: Row(
                        children: _categories.map((cat) {
                          final isSelected = _selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat),
                              selected: isSelected,
                              showCheckmark: false,
                              labelStyle: GoogleFonts.quicksand(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF64748B),
                              ),
                              selectedColor: const Color(0xFF4F46E5),
                              backgroundColor: isDark
                                  ? const Color(0xFF2D3142)
                                  : const Color(0xFFF1F5F9),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const Divider(height: 16, thickness: 0.5),

                    // Search Results List
                    Flexible(
                      child: searchResults.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(28.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.search_off_rounded,
                                      size: 44, color: Colors.grey.shade600),
                                  const SizedBox(height: 10),
                                  Text(
                                    _query.isEmpty
                                        ? 'Ketik kata kunci untuk mencari'
                                        : 'Tidak ditemukan hasil untuk "$_query"',
                                    style: GoogleFonts.quicksand(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              itemCount: searchResults.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = searchResults[index];
                                return InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () {
                                    _handleClose();
                                    if (item.targetTabIndex != null) {
                                      ref
                                          .read(bottomNavIndexProvider.notifier)
                                          .setIndex(item.targetTabIndex!);
                                    } else if (item.detailInfo != null) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${item.title}: ${item.detailInfo}',
                                            style: GoogleFonts.quicksand(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          backgroundColor:
                                              const Color(0xFF4F46E5),
                                        ),
                                      );
                                    }
                                  },
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: item.iconBgColor,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Icon(item.icon,
                                              color: item.iconColor, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.title,
                                                style: GoogleFonts.quicksand(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: isDark
                                                      ? Colors.white
                                                      : const Color(0xFF1E293B),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.subtitle,
                                                style: GoogleFonts.quicksand(
                                                  fontSize: 12,
                                                  color:
                                                      const Color(0xFF64748B),
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 14,
                                            color: Color(0xFF94A3B8)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
