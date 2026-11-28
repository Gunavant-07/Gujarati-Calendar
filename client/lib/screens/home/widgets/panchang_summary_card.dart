import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/panchang_models.dart';

/// Today's Panchang summary cards precisely matching the Sacred Sunrise mock (Image 1 & 2):
/// 1. આજની તિથિ card with orange "શુભ" pill
/// 2. ચોઘડિયા card with orange "અમૃત ☀" pill
/// 3. Side-by-side સૂર્યોદય & સૂર્યાસ્ત cards
class PanchangSummaryCard extends StatelessWidget {
  final PanchangDayData data;
  final VoidCallback? onTapDetails;

  const PanchangSummaryCard({
    super.key,
    required this.data,
    this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final slot = data.currentChoghadiya;
    final isAuspicious = slot.isAuspicious;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── CARD 1: આજની તિથિ (Tithi Card) ───────────────────────────
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppColors.darkElevated : AppColors.softPeach,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black38 : const Color(0x14FF6B35),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTapDetails,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'આજની તિથિ',
                                style: AppTypography.body14.copyWith(
                                  color: const Color(0xFFFF5E2B),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${data.paksha} ${data.tithi}',
                                style: AppTypography.display22.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: isDark ? AppColors.softCream : const Color(0xFF2B2420),
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Orange "શુભ" Pill Badge on right (from Image 1 & 2)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF5E2B), Color(0xFFF7931E)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF6B35).withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            isAuspicious ? 'શુભ' : 'અશુભ',
                            style: AppTypography.body14.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Details row: Vikram Samvat, Nakshatra, Yoga
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkElevated.withValues(alpha: 0.5)
                            : AppColors.softCream.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'વિ. સં. ${data.vikramSamvatYear} • ${data.gujaratiMonth}',
                              style: AppTypography.body12.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.goldenYellow : AppColors.warmSaffron,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Text(
                            'નક્ષત્ર: ${data.nakshatra} | યોગ: ${data.yoga}',
                            style: AppTypography.body12.copyWith(
                              fontWeight: FontWeight.w500,
                              color: isDark ? AppColors.softCream.withValues(alpha: 0.7) : AppColors.mutedBrown,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // ─── CARD 2: ચોઘડિયા (Choghadiya Card) ─────────────────────────
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppColors.darkElevated : AppColors.softPeach,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black38 : const Color(0x14FF6B35),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ચોઘડિયા',
                style: AppTypography.body14.copyWith(
                  color: const Color(0xFFF7931E),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  // Active Choghadiya orange pill with sun icon (from Image 1 & 2)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF5E2B), Color(0xFFF7931E)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B35).withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          slot.nameGujarati,
                          style: AppTypography.body14.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.wb_sunny_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Secondary quality pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkElevated
                          : AppColors.softCream,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAuspicious ? 'શુભ' : 'સામાન્ય',
                      style: AppTypography.body14.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.goldenYellow : const Color(0xFFF7931E),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Time range
                  Text(
                    slot.timeRange,
                    style: AppTypography.body12.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedBrown,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ─── CARD 3: Side-by-Side સૂર્યોદય & સૂર્યાસ્ત Cards ────────────
        Row(
          children: [
            // Left: સૂર્યોદય Card
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkElevated : AppColors.softPeach,
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black38 : const Color(0x12FF6B35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Sunrise colorful icon
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9E3D), Color(0xFFFF5E2B)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF5E2B).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '🌅',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.sunrise,
                      style: AppTypography.body14.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: isDark ? AppColors.softCream : const Color(0xFF2B2420),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'સૂર્યોદય',
                      style: AppTypography.body12.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Right: સૂર્યાસ્ત Card
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? AppColors.darkElevated : AppColors.softPeach,
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black38 : const Color(0x12FF6B35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Sunset colorful icon
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7B2CBF), Color(0xFFFF5E2B)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF7B2CBF).withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          '🌇',
                          style: TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.sunset,
                      style: AppTypography.body14.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                        color: isDark ? AppColors.softCream : const Color(0xFF2B2420),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'સૂર્યાસ્ત',
                      style: AppTypography.body12.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
