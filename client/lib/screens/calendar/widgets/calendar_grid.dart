import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/calendar_models.dart';

/// 7-column month calendar grid styled for Sacred Sunrise theme
class CalendarGrid extends StatelessWidget {
  final CalendarMonthData monthData;
  final CalendarDay? selectedDay;
  final ValueChanged<CalendarDay> onDaySelected;

  const CalendarGrid({
    super.key,
    required this.monthData,
    this.selectedDay,
    required this.onDaySelected,
  });

  static const List<String> weekdaysGujarati = [
    'રવિ',
    'સોમ',
    'મંગળ',
    'બુધ',
    'ગુરુ',
    'શુક્ર',
    'શનિ',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black38 : const Color(0x12FF6B35),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // 1. Sunrise Gradient Weekday Header Bar
          Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(colors: [AppColors.darkElevated, AppColors.darkSurface])
                  : AppColors.sunriseGradientH,
            ),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: List.generate(7, (index) {
                final isSunday = index == 0;
                return Expanded(
                  child: Text(
                    weekdaysGujarati[index],
                    textAlign: TextAlign.center,
                    style: AppTypography.body12.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isSunday
                          ? (isDark ? AppColors.goldenYellow : AppColors.goldenYellow)
                          : Colors.white,
                    ),
                  ),
                );
              }),
            ),
          ),

          // 2. 7-Column Date Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: monthData.days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
              crossAxisSpacing: 1,
              mainAxisSpacing: 1,
            ),
            itemBuilder: (context, index) {
              final day = monthData.days[index];
              return _buildDayCell(context, day, isDark);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, CalendarDay day, bool isDark) {
    final isSelected = selectedDay != null &&
        selectedDay!.date.year == day.date.year &&
        selectedDay!.date.month == day.date.month &&
        selectedDay!.date.day == day.date.day;

    if (!day.isCurrentMonth) {
      return Container(
        color: isDark
            ? AppColors.darkBase.withValues(alpha: 0.5)
            : AppColors.softCream.withValues(alpha: 0.3),
        padding: const EdgeInsets.all(4),
        child: Align(
          alignment: Alignment.topLeft,
          child: Text(
            '${day.dayNumber}',
            style: AppTypography.body12.copyWith(
              color: isDark
                  ? AppColors.softCream.withValues(alpha: 0.2)
                  : AppColors.mutedBrown.withValues(alpha: 0.25),
            ),
          ),
        ),
      );
    }

    final isSunday = day.isSunday;
    final isRedDate = isSunday || day.isHoliday;

    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
      child: InkWell(
        onTap: () => onDaySelected(day),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected
                  ? AppColors.sunriseOrange
                  : (isDark ? AppColors.darkElevated.withValues(alpha: 0.6) : AppColors.softPeach.withValues(alpha: 0.4)),
              width: isSelected ? 2.0 : 0.5,
            ),
            color: isSelected
                ? (isDark ? AppColors.darkElevated : AppColors.softCream)
                : Colors.transparent,
          ),
          padding: const EdgeInsets.all(2.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Top Row: Date Number + Moon/Holiday Icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (day.isToday)
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        gradient: AppColors.sunriseGradientH,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${day.dayNumber}',
                        style: AppTypography.body12.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(left: 2.0),
                      child: Text(
                        '${day.dayNumber}',
                        style: AppTypography.body12.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isRedDate
                              ? AppColors.sunriseOrange
                              : (isDark ? AppColors.softCream : AppColors.warmBrown),
                        ),
                      ),
                    ),

                  // Moon Phase Marker (Amas 🌑 / Punam 🌕)
                  if (day.isAmas)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.softCream : AppColors.warmBrown,
                        shape: BoxShape.circle,
                      ),
                    )
                  else if (day.isPunam)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.goldenYellow : AppColors.warmSaffron,
                          width: 1.5,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 8),
                ],
              ),

              // Gujarati Tithi label
              Expanded(
                child: Center(
                  child: Text(
                    day.gujaratiTithi,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTypography.body12.copyWith(
                      fontSize: 8.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.softCream : AppColors.warmBrown,
                    ),
                  ),
                ),
              ),

              // Events / Festival marker dot
              if (day.shradh != null || day.events.isNotEmpty || day.hasFestival || day.hasVrat)
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 2),
                  decoration: BoxDecoration(
                    color: day.isHoliday
                        ? AppColors.cautionRed
                        : AppColors.warmSaffron,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
