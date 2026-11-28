import 'package:flutter/material.dart';
import '../../design/app_colors.dart';
import '../../design/app_typography.dart';
import '../../models/panchang_models.dart';
import '../reminders/widgets/add_reminder_sheet.dart';
import 'widgets/choghadiya_timeline_strip.dart';
import 'widgets/panchang_data_table.dart';

/// Day Detail bottom sheet / side panel styled for Sacred Sunrise
class DayDetailSheet extends StatelessWidget {
  final PanchangDayData data;
  final VoidCallback? onSetReminder;

  const DayDetailSheet({
    super.key,
    required this.data,
    this.onSetReminder,
  });

  /// Static helper to display the sheet responsively
  static Future<void> show(BuildContext context, PanchangDayData data) {
    final parentContext = context;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkBase : AppColors.creamWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return FractionallySizedBox(
          heightFactor: 0.88,
          child: DayDetailSheet(
            data: data,
            onSetReminder: () {
              Navigator.pop(sheetContext);
              if (parentContext.mounted) {
                AddReminderSheet.show(
                  parentContext,
                  initialTitle: data.festivalName ?? data.vratName ?? '${data.gujaratiMonth} ${data.paksha} ${data.tithi}',
                  initialDate: data.gregorianDate,
                  initialTithiMonth: data.gujaratiMonth,
                  initialTithiPaksha: data.paksha,
                  initialTithiName: data.tithi,
                  onSave: (reminder) {
                    if (parentContext.mounted) {
                      ScaffoldMessenger.of(parentContext).showSnackBar(
                        SnackBar(
                          content: Text(
                            'રીમાઇન્ડર સેટ કર્યું: ${reminder.title}',
                            style: AppTypography.body14.copyWith(color: AppColors.surfaceWhite),
                          ),
                          backgroundColor: AppColors.sunriseOrange,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                );
              }
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final isToday = (data.gregorianDate.year == now.year &&
        data.gregorianDate.month == now.month &&
        data.gregorianDate.day == now.day);

    return Column(
      children: [
        // 1. Drag Handle
        const SizedBox(height: 12),
        Center(
          child: Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.softPeach,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. Header: Gregorian Date + Vikram Samvat Date + Close Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.gregorianFormatted,
                      style: AppTypography.display22.copyWith(
                        color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkElevated : AppColors.softCream,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'વિ. સં. ${data.vikramSamvatYear}',
                            style: AppTypography.body12.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmSaffron,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${data.gujaratiMonth} ${data.paksha} ${data.tithi}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body14.copyWith(
                              color: isDark
                                  ? AppColors.softCream.withValues(alpha: 0.9)
                                  : AppColors.warmBrown.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkElevated : AppColors.softCream,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: isDark ? AppColors.softCream : AppColors.warmBrown,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Divider(
          color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          height: 1,
        ),

        // 3. Scrollable Content Body
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Festival & Vrat Banner (if any)
                if (data.festivalName != null || data.vratName != null) ...[
                  _buildFestivalBanner(isDark),
                  const SizedBox(height: 16),
                ],

                // Choghadiya Timeline Strip (Day & Night)
                ChoghadiyaTimelineStrip(
                  daySlots: data.dayChoghadiya,
                  nightSlots: data.nightChoghadiya,
                  isToday: isToday,
                ),
                const SizedBox(height: 20),

                // Full Panchang Data Table
                PanchangDataTable(data: data),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),

        // 4. Bottom Sticky Primary Action Button: "Set reminder for this day"
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.darkElevated : AppColors.softPeach,
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x10FF6B35),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.sunriseGradientH,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sunriseOrange.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: onSetReminder,
                icon: const Icon(Icons.add_alert_rounded, size: 20, color: Colors.white),
                label: Text(
                  'આ દિવસ માટે રીમાઇન્ડર સેટ કરો (Set Reminder)',
                  style: AppTypography.body14.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFestivalBanner(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkElevated : AppColors.softCream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.warmSaffron.withValues(alpha: 0.5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x10FF6B35),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.sunriseGradientH,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.celebration_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (data.festivalName != null)
                  Text(
                    data.festivalName!,
                    style: AppTypography.display18.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                    ),
                  ),
                if (data.vratName != null)
                  Text(
                    data.vratName!,
                    style: AppTypography.body12.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmSaffron,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
