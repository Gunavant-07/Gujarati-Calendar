import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/panchang_models.dart';

/// Choghadiya table widget — two-section table (Day / Night) styled for Sacred Sunrise:
/// column headers ચોઘડિયા | શરૂઆત | અંત,
/// current active row highlighted in soft cream with sunrise border,
/// and interactive inspection pill with rounded corners.
class ChoghadiyaTimelineStrip extends StatefulWidget {
  final List<ChoghadiyaSlot> daySlots;
  final List<ChoghadiyaSlot> nightSlots;
  final bool isToday;

  const ChoghadiyaTimelineStrip({
    super.key,
    required this.daySlots,
    required this.nightSlots,
    this.isToday = false,
  });

  @override
  State<ChoghadiyaTimelineStrip> createState() => _ChoghadiyaTimelineStripState();
}

class _ChoghadiyaTimelineStripState extends State<ChoghadiyaTimelineStrip> {
  ChoghadiyaSlot? _selectedSlot;

  /// Returns true if [slot] is the currently active Choghadiya
  bool _isCurrent(ChoghadiyaSlot slot) {
    if (!widget.isToday) return false;
    final now = TimeOfDay.now();
    final nowMins = now.hour * 60 + now.minute;
    try {
      final parts = slot.timeRange.split(' - ');
      if (parts.length != 2) return false;
      int parseTime(String t) {
        final cleaned = t.trim().toUpperCase();
        final isPM = cleaned.endsWith('PM');
        final isAM = cleaned.endsWith('AM');
        final timePart = cleaned.replaceAll('AM', '').replaceAll('PM', '').trim();
        final hm = timePart.split(':');
        if (hm.length != 2) return 0;
        int h = int.parse(hm[0]);
        final m = int.parse(hm[1]);
        if (isPM && h != 12) h += 12;
        if (isAM && h == 12) h = 0;
        return h * 60 + m;
      }
      final start = parseTime(parts[0]);
      final end = parseTime(parts[1]);
      return nowMins >= start && nowMins < end;
    } catch (_) {
      return false;
    }
  }

  void _onSlotTap(ChoghadiyaSlot slot) {
    setState(() {
      _selectedSlot = (_selectedSlot == slot) ? null : slot;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'ચોઘડિયા સમયરેખા (Choghadiya Timeline)',
                style: AppTypography.display18.copyWith(
                  fontSize: 17,
                  color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (widget.isToday)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.softCream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.sunriseOrange.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.sunriseOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'લાઈવ (Live)',
                      style: AppTypography.body12.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.sunriseOrange,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // ─── Selected Slot Inspection Pill ─────────────────────────────────
        if (_selectedSlot != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkElevated : AppColors.softCream,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _selectedSlot!.isAuspicious
                    ? AppColors.sunriseOrange
                    : AppColors.cautionRed,
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: _selectedSlot!.isAuspicious
                              ? AppColors.auspiciousGreen
                              : AppColors.cautionRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_selectedSlot!.nameGujarati} (${_selectedSlot!.nameEnglish}) — ${_selectedSlot!.qualityLabel}',
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body14.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.softCream : AppColors.warmBrown,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _selectedSlot!.timeRange,
                  style: AppTypography.body12.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.sunriseOrange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ─── Day Choghadiya Table ───────────────────────────────────────────
        _ChoghadiyaTable(
          title: 'દિવસના ચોઘડિયા (Day)',
          isDay: true,
          slots: widget.daySlots,
          isDark: isDark,
          isCurrent: _isCurrent,
          selectedSlot: _selectedSlot,
          onTapSlot: _onSlotTap,
        ),

        const SizedBox(height: 18),

        // ─── Night Choghadiya Table ─────────────────────────────────────────
        _ChoghadiyaTable(
          title: 'રાત્રિના ચોઘડિયા (Night)',
          isDay: false,
          slots: widget.nightSlots,
          isDark: isDark,
          isCurrent: _isCurrent,
          selectedSlot: _selectedSlot,
          onTapSlot: _onSlotTap,
        ),

        const SizedBox(height: 14),

        // ─── Compact Legend ─────────────────────────────────────────────────
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            _legendDot(AppColors.auspiciousGreen, 'શુભ — Auspicious', isDark),
            _legendDot(AppColors.cautionRed, 'અશુભ — Inauspicious', isDark),
            _legendDot(AppColors.sunriseOrange, 'હાલ — Current', isDark),
          ],
        ),
      ],
    );
  }

  Widget _legendDot(Color color, String label, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.body12.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.softCream.withValues(alpha: 0.75)
                : AppColors.warmBrown.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
/// Single section table (day or night) with Sacred Sunrise design
// ─────────────────────────────────────────────────────────────────────────────
class _ChoghadiyaTable extends StatelessWidget {
  final String title;
  final bool isDay;
  final List<ChoghadiyaSlot> slots;
  final bool isDark;
  final bool Function(ChoghadiyaSlot) isCurrent;
  final ChoghadiyaSlot? selectedSlot;
  final ValueChanged<ChoghadiyaSlot> onTapSlot;

  const _ChoghadiyaTable({
    required this.title,
    required this.isDay,
    required this.slots,
    required this.isDark,
    required this.isCurrent,
    required this.selectedSlot,
    required this.onTapSlot,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? AppColors.darkSurface : AppColors.surfaceWhite;
    final borderColor = isDark ? AppColors.darkElevated : AppColors.softPeach;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x10FF6B35),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Section header bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(colors: [AppColors.darkElevated, AppColors.darkSurface])
                  : (isDay
                      ? AppColors.sunriseGradientH
                      : const LinearGradient(
                          colors: [Color(0xFFE88A1A), Color(0xFFFF9E3D)],
                        )),
            ),
            child: Row(
              children: [
                Icon(
                  isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTypography.body14.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Column headers
          _buildColumnHeader(),

          // Divider
          Divider(
            height: 1,
            thickness: 1,
            color: isDark ? AppColors.darkElevated : AppColors.softPeach,
          ),

          // Rows
          if (slots.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'ડેટા ઉપલબ્ધ નથી',
                style: AppTypography.body14.copyWith(
                  color: isDark
                      ? AppColors.softCream.withValues(alpha: 0.5)
                      : AppColors.mutedBrown.withValues(alpha: 0.5),
                ),
              ),
            )
          else
            ...List.generate(slots.length, (i) {
              final slot = slots[i];
              final current = isCurrent(slot);
              final isSelected = selectedSlot == slot;
              final isLast = i == slots.length - 1;
              return _buildRow(slot, current, isSelected, isLast, i.isOdd);
            }),
        ],
      ),
    );
  }

  Widget _buildColumnHeader() {
    final labelStyle = AppTypography.body12.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: AppColors.mutedBrown,
    );

    return Container(
      color: isDark
          ? AppColors.darkSurface
          : AppColors.softCream.withValues(alpha: 0.4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('ચોઘડિયા', style: labelStyle)),
          Expanded(flex: 2, child: Text('શરૂઆત', style: labelStyle, textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('અંત', style: labelStyle, textAlign: TextAlign.end)),
        ],
      ),
    );
  }

  Widget _buildRow(
    ChoghadiyaSlot slot,
    bool current,
    bool isSelected,
    bool isLast,
    bool isOdd,
  ) {
    final parts = slot.timeRange.split(' - ');
    final startTime = parts.isNotEmpty ? parts[0].trim() : '—';
    final endTime = parts.length > 1 ? parts[1].trim() : '—';

    final Color rowBg;
    if (current) {
      rowBg = isDark ? AppColors.darkElevated : AppColors.softCream;
    } else if (isSelected) {
      rowBg = isDark ? AppColors.darkElevated.withValues(alpha: 0.6) : const Color(0xFFFFE8D6);
    } else if (isDark) {
      rowBg = isOdd ? AppColors.darkBase.withValues(alpha: 0.4) : AppColors.darkSurface;
    } else {
      rowBg = isOdd ? AppColors.softCream.withValues(alpha: 0.25) : AppColors.surfaceWhite;
    }

    final nameColor = slot.isAuspicious
        ? AppColors.sunriseOrange
        : (isDark ? AppColors.softCream : AppColors.warmBrown);

    final timeStyle = AppTypography.body12.copyWith(
      fontSize: 12,
      color: isDark
          ? AppColors.softCream.withValues(alpha: 0.85)
          : AppColors.warmBrown.withValues(alpha: 0.85),
    );

    return InkWell(
      onTap: () => onTapSlot(slot),
      child: Container(
        decoration: BoxDecoration(
          color: rowBg,
          border: current
              ? const Border(
                  left: BorderSide(color: AppColors.sunriseOrange, width: 3.5),
                )
              : isSelected
                  ? const Border(
                      left: BorderSide(color: AppColors.warmSaffron, width: 3.5),
                    )
                  : Border(
                      bottom: isLast
                          ? BorderSide.none
                          : BorderSide(
                              color: isDark
                                  ? AppColors.darkElevated
                                  : AppColors.softPeach.withValues(alpha: 0.5),
                              width: 0.5,
                            ),
                    ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            // ─ Choghadiya Name ──────────────────────────────────────
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  if (current)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(right: 6),
                      decoration: const BoxDecoration(
                        color: AppColors.sunriseOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          slot.nameGujarati,
                          style: AppTypography.body14.copyWith(
                            fontWeight: FontWeight.w700,
                            color: nameColor,
                          ),
                        ),
                        Text(
                          slot.nameEnglish,
                          style: AppTypography.body12.copyWith(
                            fontSize: 10,
                            color: AppColors.mutedBrown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ─ Start Time ───────────────────────────────────────────
            Expanded(
              flex: 2,
              child: Text(
                startTime,
                style: timeStyle.copyWith(
                  fontWeight: (current || isSelected) ? FontWeight.w700 : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // ─ End Time ─────────────────────────────────────────────
            Expanded(
              flex: 2,
              child: Text(
                endTime,
                style: timeStyle.copyWith(
                  fontWeight: (current || isSelected) ? FontWeight.w700 : FontWeight.normal,
                ),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
