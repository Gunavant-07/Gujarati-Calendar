import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';

enum QuickActionType {
  calendar,
  choghadiya,
  muhurat,
  festivals,
  rashi,
  chatbot,
}

/// Quick-access row showing secondary actions: Festivals / Rashi / Chatbot.
/// Sacred Sunrise style: rounded cards, soft warm shadow, gradient icons.
class QuickActionsRow extends StatelessWidget {
  final ValueChanged<QuickActionType>? onActionSelected;

  const QuickActionsRow({
    super.key,
    this.onActionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = [
      (
        type: QuickActionType.festivals,
        icon: Icons.celebration_rounded,
        labelGujarati: 'તહેવારો',
        labelEnglish: 'Festivals',
        color: AppColors.sunriseOrange,
      ),
      (
        type: QuickActionType.rashi,
        icon: Icons.stars_rounded,
        labelGujarati: 'રાશિફળ',
        labelEnglish: 'Rashi',
        color: AppColors.warmSaffron,
      ),
      (
        type: QuickActionType.chatbot,
        icon: Icons.chat_bubble_rounded,
        labelGujarati: 'AI સહાયક',
        labelEnglish: 'Ask Panchang',
        color: const Color(0xFFE88A1A),
      ),
    ];

    return Row(
      children: items.map((item) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: _buildActionItem(context, item, isDark),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionItem(
    BuildContext context,
    ({QuickActionType type, IconData icon, String labelGujarati, String labelEnglish, Color color}) item,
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
            color: isDark ? Colors.black26 : const Color(0x0EFF6B35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onActionSelected?.call(item.type),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 6.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    item.icon,
                    size: 22,
                    color: item.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.labelGujarati,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body12.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.softCream : AppColors.warmBrown,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.labelEnglish,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body12.copyWith(
                    fontSize: 9,
                    color: AppColors.mutedBrown,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
