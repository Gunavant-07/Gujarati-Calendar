import 'package:flutter/material.dart';
import '../../design/app_colors.dart';

enum FestivalTradition {
  all,
  hindu,
  jain,
  bankHoliday,
  vrat,
}

/// Detailed festival model per docs/feature-spec.md Section 5 & docs/design-spec.md Section 4.7
class FestivalItem {
  final String id;
  final String nameGujarati;
  final String nameEnglish;
  final String date; // YYYY-MM-DD
  final String dateFormatted;
  final int dayNumber;
  final int monthNumber;
  final int year;
  final String gujaratiMonth;
  final String paksha;
  final String tithi;
  final String tradition; // hindu, jain, bank_holiday, vrat
  final String traditionGujarati;
  final String significance;
  final String? description;
  final List<String> rituals;
  final bool isMajor;
  final bool isBankHoliday;

  const FestivalItem({
    required this.id,
    required this.nameGujarati,
    required this.nameEnglish,
    required this.date,
    required this.dateFormatted,
    required this.dayNumber,
    required this.monthNumber,
    required this.year,
    required this.gujaratiMonth,
    required this.paksha,
    required this.tithi,
    required this.tradition,
    required this.traditionGujarati,
    required this.significance,
    this.description,
    this.rituals = const [],
    this.isMajor = false,
    this.isBankHoliday = false,
  });

  Color get traditionColor {
    if (isBankHoliday || tradition == 'bank_holiday') return AppColors.deepMaroon;
    if (tradition == 'jain') return AppColors.antiqueGold;
    if (tradition == 'vrat') return AppColors.antiqueGold;
    return AppColors.marigoldSaffron;
  }

  IconData get traditionIcon {
    if (isBankHoliday || tradition == 'bank_holiday') return Icons.account_balance_outlined;
    if (tradition == 'jain') return Icons.spa_outlined;
    if (tradition == 'vrat') return Icons.volunteer_activism_outlined;
    return Icons.celebration_outlined;
  }

  factory FestivalItem.fromJson(Map<String, dynamic> json) {
    final rawRituals = json['rituals'] as List<dynamic>? ?? [];

    return FestivalItem(
      id: json['id'] as String? ?? '',
      nameGujarati: json['name_gujarati'] as String? ?? '',
      nameEnglish: json['name_english'] as String? ?? '',
      date: json['date'] as String? ?? '',
      dateFormatted: json['date_formatted'] as String? ?? '',
      dayNumber: (json['day_number'] as num?)?.toInt() ?? 1,
      monthNumber: (json['month_number'] as num?)?.toInt() ?? 1,
      year: (json['year'] as num?)?.toInt() ?? 2026,
      gujaratiMonth: json['gujarati_month'] as String? ?? '',
      paksha: json['paksha'] as String? ?? '',
      tithi: json['tithi'] as String? ?? '',
      tradition: json['tradition'] as String? ?? 'hindu',
      traditionGujarati: json['tradition_gujarati'] as String? ?? 'હિન્દુ તહેવાર',
      significance: json['significance'] as String? ?? '',
      description: json['description'] as String?,
      rituals: rawRituals.map((e) => e.toString()).toList(),
      isMajor: json['is_major'] as bool? ?? false,
      isBankHoliday: json['is_bank_holiday'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_gujarati': nameGujarati,
      'name_english': nameEnglish,
      'date': date,
      'date_formatted': dateFormatted,
      'day_number': dayNumber,
      'month_number': monthNumber,
      'year': year,
      'gujarati_month': gujaratiMonth,
      'paksha': paksha,
      'tithi': tithi,
      'tradition': tradition,
      'tradition_gujarati': traditionGujarati,
      'significance': significance,
      if (description != null) 'description': description,
      'rituals': rituals,
      'is_major': isMajor,
      'is_bank_holiday': isBankHoliday,
    };
  }
}

/// Month grouping container for festival lists
class FestivalMonthGroup {
  final int monthNumber;
  final String monthNameGujarati;
  final String monthNameEnglish;
  final int year;
  final List<FestivalItem> festivals;

  const FestivalMonthGroup({
    required this.monthNumber,
    required this.monthNameGujarati,
    required this.monthNameEnglish,
    required this.year,
    required this.festivals,
  });

  factory FestivalMonthGroup.fromJson(Map<String, dynamic> json) {
    final rawList = json['festivals'] as List<dynamic>? ?? [];
    return FestivalMonthGroup(
      monthNumber: (json['month_number'] as num?)?.toInt() ?? 1,
      monthNameGujarati: json['month_name_gujarati'] as String? ?? '',
      monthNameEnglish: json['month_name_english'] as String? ?? '',
      year: (json['year'] as num?)?.toInt() ?? 2026,
      festivals: rawList
          .map((e) => FestivalItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
