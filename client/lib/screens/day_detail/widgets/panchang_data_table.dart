import 'package:flutter/material.dart';
import '../../../design/app_colors.dart';
import '../../../design/app_typography.dart';
import '../../../models/panchang_models.dart';

/// Full Panchang key-value data table styled for Sacred Sunrise theme
class PanchangDataTable extends StatelessWidget {
  final PanchangDayData data;

  const PanchangDataTable({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Core Panchang Angas
        _buildSectionCard(
          title: 'પંચાંગ અંગ (Panchang Elements)',
          icon: Icons.auto_stories_rounded,
          isDark: isDark,
          rows: [
            _RowItem('તિથિ (Tithi)', '${data.paksha} ${data.tithi}'),
            _RowItem('વાર (Vaar / Day)', data.vaar),
            _RowItem('નક્ષત્ર (Nakshatra)', data.nakshatra),
            _RowItem('યોગ (Yoga)', data.yoga),
            _RowItem('કરણ (Karana)', data.karana),
            _RowItem('સંવત (Samvat)', 'વિક્રમ સંવત ${data.vikramSamvatYear}, ${data.gujaratiMonth} માસ'),
          ],
        ),
        const SizedBox(height: 16),

        // 2. Sun & Moon Timings
        _buildSectionCard(
          title: 'સૂર્ય અને ચંદ્ર સમય (Sun & Moon Timings)',
          icon: Icons.wb_twilight_rounded,
          isDark: isDark,
          rows: [
            _RowItem('સૂર્યોદય (Sunrise)', data.sunrise),
            _RowItem('સૂર્યાસ્ત (Sunset)', data.sunset),
            _RowItem('ચંદ્રોદય (Moonrise)', data.moonrise),
            _RowItem('ચંદ્રાસ્ત (Moonset)', data.moonset),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Auspicious & Inauspicious Muhurats
        _buildSectionCard(
          title: 'શુભ અને અશુભ મુહૂર્ત (Auspicious & Inauspicious Timings)',
          icon: Icons.timer_rounded,
          isDark: isDark,
          rows: [
            _RowItem(
              'અભિજિત મુહૂર્ત (Abhijit)',
              data.abhijitMuhurat,
              highlightColor: AppColors.auspiciousGreen,
            ),
            _RowItem(
              'રાહુ કાળ (Rahu Kaal)',
              data.rahuKaal,
              highlightColor: AppColors.cautionRed,
            ),
            _RowItem('યમગંડ (Yamaganda)', data.yamaganda),
            _RowItem('ગુલિકા કાળ (Gulika Kaal)', data.gulikaKaal),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required bool isDark,
    required List<_RowItem> rows,
  }) {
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
            color: isDark ? Colors.black26 : const Color(0x10FF6B35),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.softCream,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: AppColors.sunriseOrange),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.display18.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.goldenYellow : AppColors.sunriseOrange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(
            color: isDark ? AppColors.darkElevated : AppColors.softPeach,
            height: 1,
            thickness: 1,
          ),
          const SizedBox(height: 8),
          ...rows.map((row) => _buildRow(row, isDark)),
        ],
      ),
    );
  }

  Widget _buildRow(_RowItem row, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              row.key,
              style: AppTypography.body12.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.mutedBrown,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              row.value,
              style: AppTypography.body14.copyWith(
                fontSize: 13,
                fontWeight: row.highlightColor != null ? FontWeight.w700 : FontWeight.w600,
                color: row.highlightColor ??
                    (isDark ? AppColors.softCream : AppColors.warmBrown),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RowItem {
  final String key;
  final String value;
  final Color? highlightColor;

  const _RowItem(this.key, this.value, {this.highlightColor});
}
