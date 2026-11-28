import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/calendar_models.dart';
import '../../services/panchang_api_service.dart';
import '../day_detail/day_detail_sheet.dart';
import 'widgets/calendar_grid.dart';
import 'widgets/calendar_header.dart';
import 'widgets/diary_page_flip.dart';

/// Calendar screen implementing Sacred Sunrise month view and diary page-flip interaction
class CalendarScreen extends StatefulWidget {
  final DateTime? initialDate;
  final PanchangApiService? apiService;

  const CalendarScreen({
    super.key,
    this.initialDate,
    this.apiService,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final PanchangApiService _apiService;
  late DateTime _currentMonthDate;
  late DateTime _today;
  late CalendarMonthData _monthData;
  CalendarDay? _selectedDay;
  bool _isForward = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? PanchangApiService();
    _today = DateTime.now();
    _currentMonthDate = widget.initialDate ?? DateTime(_today.year, _today.month, 1);
    _monthData = CalendarMonthData.generateFor(
      _currentMonthDate.year,
      _currentMonthDate.month,
    );
    _loadMonthData();
  }

  Future<void> _loadMonthData() async {
    setState(() => _isLoading = true);
    final monthData = await _apiService.getMonthlyCalendar(
      year: _currentMonthDate.year,
      month: _currentMonthDate.month,
    );
    if (mounted) {
      setState(() {
        _monthData = monthData;
        _isLoading = false;
      });
    }
  }

  bool get _isCurrentMonth {
    return _currentMonthDate.year == _today.year &&
        _currentMonthDate.month == _today.month;
  }

  void _goToPreviousMonth() {
    setState(() {
      _isForward = false;
      _currentMonthDate = DateTime(
        _currentMonthDate.year,
        _currentMonthDate.month - 1,
        1,
      );
      _selectedDay = null;
    });
    _loadMonthData();
  }

  void _goToNextMonth() {
    setState(() {
      _isForward = true;
      _currentMonthDate = DateTime(
        _currentMonthDate.year,
        _currentMonthDate.month + 1,
        1,
      );
      _selectedDay = null;
    });
    _loadMonthData();
  }

  void _jumpToToday() {
    if (_isCurrentMonth) return;
    setState(() {
      _isForward = _currentMonthDate.isBefore(_today);
      _currentMonthDate = DateTime(_today.year, _today.month, 1);
      _selectedDay = null;
    });
    _loadMonthData();
  }

  Future<void> _onDaySelected(CalendarDay day) async {
    setState(() {
      _selectedDay = day;
    });

    final dayData = await _apiService.getDailyPanchang(date: day.date);
    if (mounted) {
      DayDetailSheet.show(context, dayData);
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
          event.logicalKey == LogicalKeyboardKey.pageDown) {
        _goToNextMonth();
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
          event.logicalKey == LogicalKeyboardKey.pageUp) {
        _goToPreviousMonth();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageKeyString = '${_currentMonthDate.year}-${_currentMonthDate.month}';

    return KeyboardListener(
      focusNode: FocusNode()..requestFocus(),
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBase : AppColors.creamWhite,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: const Color(0x14FF6B35),
          leading: Navigator.canPop(context) ? IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: isDark ? AppColors.softCream : AppColors.warmBrown,
            ),
            onPressed: () => Navigator.maybePop(context),
          ) : null,
          automaticallyImplyLeading: false,
          title: Text(
            'માસિક પંચાંગ (Calendar)',
            style: AppTypography.display18.copyWith(
              color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.calendar_today_outlined,
                color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
              ),
              tooltip: 'Jump to today',
              onPressed: _jumpToToday,
            ),
            const SizedBox(width: 8),
          ],
          bottom: _isLoading
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    color: AppColors.sunriseOrange,
                    backgroundColor: AppColors.softPeach,
                  ),
                )
              : null,
        ),
        body: SafeArea(
          child: GestureDetector(
            onVerticalDragEnd: (details) {
              final dragDistance = details.velocity.pixelsPerSecond.dy;
              if (dragDistance < -200) {
                _goToNextMonth();
              } else if (dragDistance > 200) {
                _goToPreviousMonth();
              }
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                children: [
                  // 1. Calendar Month Header & Navigation Chevrons
                  CalendarHeader(
                    monthData: _monthData,
                    isCurrentMonth: _isCurrentMonth,
                    onPreviousMonth: _goToPreviousMonth,
                    onNextMonth: _goToNextMonth,
                    onJumpToToday: _jumpToToday,
                  ),
                  const SizedBox(height: 12),

                  // 2. Animated Diary Page-Flip Month Grid
                  DiaryPageFlip(
                    pageKey: ValueKey<String>(pageKeyString),
                    isForward: _isForward,
                    child: CalendarGrid(
                      monthData: _monthData,
                      selectedDay: _selectedDay,
                      onDaySelected: (day) => _onDaySelected(day),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Legend / Notes (Sacred Sunrise styled)
                  _buildLegend(isDark),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0CFF6B35),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _legendItem(
            color: AppColors.sunriseOrange,
            label: 'આજનો દિવસ (Today)',
            isCircle: true,
            isDark: isDark,
          ),
          _legendItem(
            color: AppColors.warmSaffron,
            label: 'તહેવાર (Festival)',
            isCircle: false,
            isDark: isDark,
          ),
          _legendItem(
            color: AppColors.goldenYellow,
            label: 'વ્રત / એકાદશી (Vrat)',
            isCircle: false,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _legendItem({
    required Color color,
    required String label,
    required bool isCircle,
    required bool isDark,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.body12.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.softCream.withValues(alpha: 0.85)
                : AppColors.warmBrown.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}
