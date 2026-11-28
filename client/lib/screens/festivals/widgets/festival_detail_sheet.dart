import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/festival_models.dart';

/// Bottom-sheet detail view for a single festival/holiday.
///
/// Shows name, date with Tithi, tradition badge, significance,
/// description, rituals list, and a "Set Reminder" action button.
class FestivalDetailSheet extends StatelessWidget {
  final FestivalItem festival;
  final VoidCallback? onSetReminder;

  const FestivalDetailSheet({
    super.key,
    required this.festival,
    this.onSetReminder,
  });

  /// Convenience static to open as a modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required FestivalItem festival,
    VoidCallback? onSetReminder,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FestivalDetailSheet(
        festival: festival,
        onSetReminder: onSetReminder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      constraints: BoxConstraints(maxHeight: screenH * 0.75),
      decoration: BoxDecoration(
        color: isDark ? AppColors.indigoNight : AppColors.parchmentIvory,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        border: Border(
          top: BorderSide(color: AppColors.antiqueGold.withValues(alpha: 0.5)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.antiqueGold.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header: Icon + Name + Tradition badge ──
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tradition icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: festival.traditionColor.withValues(alpha: isDark ? 0.2 : 0.12),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: festival.traditionColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Icon(
                          festival.traditionIcon,
                          size: 24,
                          color: festival.traditionColor,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              festival.nameGujarati,
                              style: AppTypography.display22.copyWith(
                                color: isDark ? AppColors.parchmentIvory : AppColors.deepMaroon,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (festival.nameEnglish.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                festival.nameEnglish,
                                style: AppTypography.body14.copyWith(
                                  color: isDark
                                      ? AppColors.parchmentIvory.withValues(alpha: 0.6)
                                      : AppColors.charcoalInk.withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // ── Date + Tithi row ──
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.charcoalInk.withValues(alpha: 0.35)
                          : AppColors.antiqueGold.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppColors.antiqueGold.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: isDark ? AppColors.antiqueGold : AppColors.deepMaroon,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${festival.dateFormatted}  •  ${festival.gujaratiMonth} ${festival.paksha} ${festival.tithi}',
                            style: AppTypography.body14.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.antiqueGold : AppColors.deepMaroon,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // ── Tradition + Bank Holiday badges ──
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _badge(
                        festival.traditionGujarati,
                        festival.traditionColor,
                        isDark,
                      ),
                      if (festival.isBankHoliday)
                        _badge(
                          '🏛️ સરકારી રજા',
                          AppColors.deepMaroon,
                          isDark,
                        ),
                      if (festival.isMajor)
                        _badge(
                          '⭐ મુખ્ય તહેવાર',
                          AppColors.marigoldSaffron,
                          isDark,
                        ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ── Significance ──
                  if (festival.significance.isNotEmpty) ...[
                    _sectionLabel('મહત્ત્વ (Significance)', isDark),
                    const SizedBox(height: 6),
                    Text(
                      festival.significance,
                      style: AppTypography.body16.copyWith(
                        color: isDark ? AppColors.parchmentIvory : AppColors.charcoalInk,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Description ──
                  if (festival.description != null && festival.description!.isNotEmpty) ...[
                    _sectionLabel('વર્ણન (Description)', isDark),
                    const SizedBox(height: 6),
                    Text(
                      festival.description!,
                      style: AppTypography.body14.copyWith(
                        color: isDark
                            ? AppColors.parchmentIvory.withValues(alpha: 0.8)
                            : AppColors.charcoalInk.withValues(alpha: 0.85),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Rituals ──
                  if (festival.rituals.isNotEmpty) ...[
                    _sectionLabel('વિધિ (Rituals)', isDark),
                    const SizedBox(height: 8),
                    ...festival.rituals.asMap().entries.map((e) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: AppColors.marigoldSaffron,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                e.value,
                                style: AppTypography.body14.copyWith(
                                  color: isDark
                                      ? AppColors.parchmentIvory.withValues(alpha: 0.85)
                                      : AppColors.charcoalInk,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],

                  // ── Set Reminder button ──
                  if (onSetReminder != null) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop(); // Close detail sheet
                          onSetReminder!();
                        },
                        icon: const Icon(Icons.add_alert_outlined, size: 18),
                        label: Text(
                          'રીમાઇન્ડર સેટ કરો (Set Reminder)',
                          style: AppTypography.body14.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.parchmentIvory,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepMaroon,
                          foregroundColor: AppColors.parchmentIvory,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, bool isDark) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.marigoldSaffron,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: AppTypography.body14.copyWith(
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.marigoldSaffron : AppColors.deepMaroon,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _badge(String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: AppTypography.body12.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
