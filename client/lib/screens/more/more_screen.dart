import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../chatbot/chat_screen.dart';
import '../festivals/festivals_screen.dart';
import '../rashi/rashi_screen.dart';
import '../reminders/reminders_screen.dart';
import '../settings/settings_screen.dart';

/// "More" tab screen — secondary navigation for Festivals, Rashi, Chatbot,
/// Reminders, and Settings styled for Sacred Sunrise theme.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final menuItems = [
      _MenuItem(
        icon: Icons.celebration_rounded,
        titleGuj: 'તહેવારો અને રજાઓ',
        titleEn: 'Festivals & Holidays',
        color: AppColors.sunriseOrange,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FestivalsScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.stars_rounded,
        titleGuj: 'રાશિફળ',
        titleEn: 'Rashi / Horoscope',
        color: AppColors.warmSaffron,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RashiScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.chat_bubble_rounded,
        titleGuj: 'પંચાંગ સહાયક (AI Chat)',
        titleEn: 'Ask Panchang',
        color: const Color(0xFFE88A1A),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.notifications_rounded,
        titleGuj: 'રીમાઇન્ડર્સ',
        titleEn: 'Reminders',
        color: AppColors.sunriseOrange,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RemindersScreen()),
        ),
      ),
      _MenuItem(
        icon: Icons.settings_rounded,
        titleGuj: 'સેટિંગ્સ',
        titleEn: 'Settings',
        color: AppColors.mutedBrown,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
      ),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBase : AppColors.creamWhite,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x14FF6B35),
        title: Text(
          'વધુ વિકલ્પો',
          style: AppTypography.display22.copyWith(
            color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          itemCount: menuItems.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = menuItems[index];
            return _buildMenuItem(context, item, isDark);
          },
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    _MenuItem item,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    item.icon,
                    size: 22,
                    color: item.color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.titleGuj,
                        style: AppTypography.body16.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? AppColors.softCream
                              : AppColors.warmBrown,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.titleEn,
                        style: AppTypography.body12.copyWith(
                          fontSize: 11,
                          color: AppColors.mutedBrown,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: AppColors.softPeach,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String titleGuj;
  final String titleEn;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.titleGuj,
    required this.titleEn,
    required this.color,
    required this.onTap,
  });
}
