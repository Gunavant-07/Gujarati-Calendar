import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/calendar_models.dart';

/// Month header with navigation chevrons and "Jump to today" action
class CalendarHeader extends StatelessWidget {
  final CalendarMonthData monthData;
  final bool isCurrentMonth;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onJumpToToday;

  const CalendarHeader({
    super.key,
    required this.monthData,
    required this.isCurrentMonth,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onJumpToToday,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Backward chevron (Previous month) - min 44x44px target
            IconButton(
              onPressed: onPreviousMonth,
              icon: Icon(
                Icons.chevron_left_rounded,
                size: 32,
                color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
              ),
              tooltip: 'Previous Month (Swipe Down / Page Up)',
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),

            // Month + Year in Display type
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${monthData.monthNameGujarati} ${monthData.year}',
                    textAlign: TextAlign.center,
                    style: AppTypography.display22.copyWith(
                      color: isDark ? AppColors.softCream : AppColors.warmBrown,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkElevated
                          : AppColors.softCream,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'વિ. સં. ${monthData.vikramSamvatYear} • ${monthData.vikramSamvatMonth}',
                      textAlign: TextAlign.center,
                      style: AppTypography.body12.copyWith(
                        color: AppColors.warmSaffron,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Forward chevron (Next month) - min 44x44px target
            IconButton(
              onPressed: onNextMonth,
              icon: Icon(
                Icons.chevron_right_rounded,
                size: 32,
                color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
              ),
              tooltip: 'Next Month (Swipe Up / Page Down)',
              padding: const EdgeInsets.all(8),
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            ),
          ],
        ),
        
        // "Jump to today" action button (appears only if not viewing current month)
        if (!isCurrentMonth) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: onJumpToToday,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: AppColors.sunriseGradientH,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sunriseOrange.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.today_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'આજે જાઓ (Jump to today)',
                    style: AppTypography.body12.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
