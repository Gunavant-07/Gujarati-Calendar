import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/panchang_models.dart';

/// Horizontal scroll strip displaying upcoming festivals and vrat
/// Sacred Sunrise style: soft warm cards, rounded corners, pill badges
class UpcomingFestivalsStrip extends StatelessWidget {
  final List<UpcomingFestival> festivals;
  final ValueChanged<UpcomingFestival>? onFestivalTap;

  const UpcomingFestivalsStrip({
    super.key,
    required this.festivals,
    this.onFestivalTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'આગામી તહેવારો અને વ્રત',
              style: AppTypography.display18.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
              ),
            ),
            Text(
              'બધા જુઓ →',
              style: AppTypography.body12.copyWith(
                color: AppColors.warmSaffron,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: festivals.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final festival = festivals[index];
              return _buildFestivalCard(context, festival, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFestivalCard(
    BuildContext context,
    UpcomingFestival festival,
    bool isDark,
  ) {
    return Container(
      width: 156,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.darkElevated
              : AppColors.softPeach,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x10FF6B35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onFestivalTap?.call(festival),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softCream,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        festival.dateLabel,
                        style: AppTypography.body12.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sunriseOrange,
                        ),
                      ),
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.warmSaffron,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    festival.nameGujarati,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body14.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.softCream : AppColors.warmBrown,
                    ),
                  ),
                ),
                Text(
                  '${festival.daysRemaining} દિવસ બાકી',
                  style: AppTypography.body12.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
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
