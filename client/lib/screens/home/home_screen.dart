import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/panchang_models.dart';
import '../../services/panchang_api_service.dart';
import '../chatbot/chat_screen.dart';
import '../festivals/festivals_screen.dart';
import '../rashi/rashi_screen.dart';
import '../reminders/reminders_screen.dart';
import '../reminders/widgets/add_reminder_sheet.dart';
import 'widgets/panchang_summary_card.dart';
import 'widgets/quick_actions_row.dart';
import 'widgets/upcoming_festivals_strip.dart';

/// Home screen exactly matching the Sacred Sunrise visual design
class HomeScreen extends StatefulWidget {
  final PanchangApiService? apiService;

  const HomeScreen({
    super.key,
    this.apiService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final PanchangApiService _apiService;
  late PanchangDayData _todayData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PanchangApiService();
    _todayData = PanchangDayData.mockToday();
    _loadTodayData();
  }

  Future<void> _loadTodayData() async {
    setState(() => _isLoading = true);
    final data = await _apiService.getDailyPanchang();
    if (mounted) {
      setState(() {
        _todayData = data;
        _isLoading = false;
      });
    }
  }

  void _onQuickAction(QuickActionType type) {
    if (type == QuickActionType.festivals) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const FestivalsScreen(),
        ),
      );
      return;
    }

    if (type == QuickActionType.rashi) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const RashiScreen(),
        ),
      );
      return;
    }

    if (type == QuickActionType.chatbot) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ChatScreen(),
        ),
      );
      return;
    }
  }

  void _onAddReminder() {
    AddReminderSheet.show(
      context,
      onSave: (newItem) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'રીમાઇન્ડર સાચવ્યું: ${newItem.title}',
              style: AppTypography.body14.copyWith(color: AppColors.surfaceWhite),
            ),
            backgroundColor: AppColors.sunriseOrange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            action: SnackBarAction(
              label: 'જુઓ (View)',
              textColor: AppColors.goldenYellow,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RemindersScreen(),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final dayNum = now.day;
    final monthGujarati = _getGujaratiMonthName(now.month);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBase : AppColors.creamWhite,
      body: RefreshIndicator(
        onRefresh: _loadTodayData,
        color: AppColors.sunriseOrange,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ─── 1. Vibrant Top Sunrise Hero Section (from Image 1 & 2) ───
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF2A170F),
                            Color(0xFF1E110A),
                          ],
                        )
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFFFF5E2B),
                            Color(0xFFFF7E39),
                            Color(0xFFF7931E),
                            Color(0xFFFFA94D),
                          ],
                          stops: [0.0, 0.35, 0.7, 1.0],
                        ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Top row: App title + Notifications button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'ગુજરાતી પંચાંગ',
                                  style: AppTypography.display18.copyWith(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                              tooltip: 'મારા રીમાઇન્ડર્સ',
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const RemindersScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),

                        // Subtitle: Greeting
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              '🙏 ',
                              style: TextStyle(fontSize: 14),
                            ),
                            Text(
                              'શુભ પ્રભાત',
                              style: AppTypography.body14.copyWith(
                                color: Colors.white.withValues(alpha: 0.95),
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        // Big Bold Date Header: e.g. "24 નવેમ્બર"
                        Text(
                          '$dayNum $monthGujarati',
                          textAlign: TextAlign.center,
                          style: AppTypography.display28.copyWith(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),

                        // Date Subtitle: e.g. "રવિવાર · કારતક શુક્લ એકાદશી"
                        Text(
                          '${_todayData.vaar.split(' ')[0]} · ${_todayData.gujaratiMonth} ${_todayData.paksha} ${_todayData.tithi}',
                          textAlign: TextAlign.center,
                          style: AppTypography.body14.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),

                        // 3D Glowing Sun Orb Illustration in Center (Image 1 & 2)
                        _buildGlowingSun(isDark),
                      ],
                    ),
                  ),
                ),
              ),

              // ─── 2. Curved White Card Sheet Container ───────────────────
              Transform.translate(
                offset: const Offset(0, -18),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBase : AppColors.creamWhite,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 18,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Today's Panchang summary card (matches Image 1 & 2 layout)
                      PanchangSummaryCard(
                        data: _todayData,
                        onTapDetails: () {},
                      ),
                      const SizedBox(height: 20),

                      // Quick Actions (Festivals, Rashi, Ask Panchang)
                      QuickActionsRow(
                        onActionSelected: _onQuickAction,
                      ),
                      const SizedBox(height: 22),

                      // Upcoming Festivals Strip
                      UpcomingFestivalsStrip(
                        festivals: _todayData.upcomingFestivals,
                        onFestivalTap: (festival) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${festival.nameGujarati} (${festival.dateLabel})',
                                style: AppTypography.body14.copyWith(color: AppColors.surfaceWhite),
                              ),
                              backgroundColor: AppColors.sunriseOrange,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      // ─── 3. Floating Action Button: "+ રીમાઇન્ડર (Reminder)" ────────────
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF5E2B), Color(0xFFF7931E)],
          ),
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF6B35).withValues(alpha: 0.42),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _onAddReminder,
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          icon: const Icon(Icons.add_alert_rounded, color: Colors.white, size: 20),
          label: Text(
            '+ રીમાઇન્ડર (Reminder)',
            style: AppTypography.body14.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }

  /// 3D Glowing Sun illustration matching Image 1 & 2
  Widget _buildGlowingSun(bool isDark) {
    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [
            Color(0xFFFFE066),
            Color(0xFFFFA94D),
            Color(0xFFFF7E39),
          ],
          stops: [0.35, 0.75, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB703).withValues(alpha: 0.55),
            blurRadius: 30,
            spreadRadius: 8,
          ),
          BoxShadow(
            color: const Color(0xFFFF5E2B).withValues(alpha: 0.35),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFF3B0),
                Color(0xFFFFC300),
                Color(0xFFFF9E00),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(
              Icons.wb_sunny_rounded,
              size: 26,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  String _getGujaratiMonthName(int month) {
    const months = [
      'જાન્યુઆરી',
      'ફેબ્રુઆરી',
      'માર્ચ',
      'એપ્રિલ',
      'મે',
      'જૂન',
      'જુલાઈ',
      'ઓગસ્ટ',
      'સપ્ટેમ્બર',
      'ઓક્ટોબર',
      'નવેમ્બર',
      'ડિસેમ્બર',
    ];
    if (month >= 1 && month <= 12) {
      return months[month - 1];
    }
    return '';
  }
}
