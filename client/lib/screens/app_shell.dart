import 'package:flutter/material.dart';
import '../design/app_colors.dart';
import '../design/app_typography.dart';
import '../services/panchang_api_service.dart';
import 'home/home_screen.dart';
import 'calendar/calendar_screen.dart';
import 'choghadiya/choghadiya_screen.dart';
import 'muhurat/muhurat_screen.dart';
import 'more/more_screen.dart';

/// App shell matching the clean Sacred Sunrise bottom navigation bar (Image 1 & 2)
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  final PanchangApiService _apiService = PanchangApiService();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(apiService: _apiService),
          CalendarScreen(apiService: _apiService),
          ChoghadiyaScreen(apiService: _apiService),
          MuhuratScreen(apiService: _apiService),
          const MoreScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkElevated : const Color(0xFFFFE4C4),
              width: 1.2,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black38 : const Color(0x12FF6B35),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  index: 0,
                  emoji: '🏠',
                  icon: Icons.home_rounded,
                  label: 'હોમ',
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 1,
                  emoji: '📅',
                  icon: Icons.calendar_month_rounded,
                  label: 'કેલેન્ડર',
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 2,
                  emoji: '⏱',
                  icon: Icons.access_time_filled_rounded,
                  label: 'ચોઘડિયા',
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 3,
                  emoji: '🕉',
                  icon: Icons.auto_awesome,
                  label: 'મુહૂર્ત',
                  isDark: isDark,
                ),
                _buildNavItem(
                  index: 4,
                  emoji: '⋯',
                  icon: Icons.more_horiz_rounded,
                  label: 'વધુ',
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String emoji,
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    final isActive = _currentIndex == index;
    final activeColor = isDark ? AppColors.goldenYellow : const Color(0xFFFF5E2B);
    final inactiveColor = isDark
        ? AppColors.softCream.withValues(alpha: 0.45)
        : const Color(0xFFA09890);

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: TextStyle(
                fontSize: 18,
                color: isActive ? null : Colors.grey,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTypography.body12.copyWith(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
