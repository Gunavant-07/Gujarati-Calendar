import 'package:flutter/material.dart';

enum RashiPeriod {
  today('today', 'આજનું'),
  weekly('weekly', 'સાપ્તાહિક'),
  monthly('monthly', 'માસિક');

  final String key;
  final String labelGujarati;
  const RashiPeriod(this.key, this.labelGujarati);
}

class RashiAspect {
  final String category;
  final String categoryEn;
  final String prediction;
  final int score;

  const RashiAspect({
    required this.category,
    required this.categoryEn,
    required this.prediction,
    required this.score,
  });

  factory RashiAspect.fromJson(Map<String, dynamic> json) {
    return RashiAspect(
      category: json['category'] as String? ?? 'સામાન્ય',
      categoryEn: json['category_en'] as String? ?? 'General',
      prediction: json['prediction'] as String? ?? '',
      score: (json['score'] as num?)?.toInt() ?? 80,
    );
  }
}

class RashiLucky {
  final String luckyColor;
  final String luckyColorEn;
  final int luckyNumber;
  final String luckyDay;
  final String luckyDayEn;
  final String rulingPlanet;
  final String rulingPlanetEn;
  final String element;
  final List<String> nameLetters;

  const RashiLucky({
    required this.luckyColor,
    required this.luckyColorEn,
    required this.luckyNumber,
    required this.luckyDay,
    required this.luckyDayEn,
    required this.rulingPlanet,
    required this.rulingPlanetEn,
    required this.element,
    required this.nameLetters,
  });

  factory RashiLucky.fromJson(Map<String, dynamic> json) {
    final rawLetters = json['name_letters'] as List<dynamic>? ?? [];
    return RashiLucky(
      luckyColor: json['lucky_color'] as String? ?? '',
      luckyColorEn: json['lucky_color_en'] as String? ?? '',
      luckyNumber: (json['lucky_number'] as num?)?.toInt() ?? 1,
      luckyDay: json['lucky_day'] as String? ?? '',
      luckyDayEn: json['lucky_day_en'] as String? ?? '',
      rulingPlanet: json['ruling_planet'] as String? ?? '',
      rulingPlanetEn: json['ruling_planet_en'] as String? ?? '',
      element: json['element'] as String? ?? '',
      nameLetters: rawLetters.map((e) => e.toString()).toList(),
    );
  }
}

class RashiSummaryItem {
  final String id;
  final String nameGujarati;
  final String nameEnglish;
  final String symbolGujarati;
  final String symbolEnglish;
  final int order;
  final List<String> nameLetters;
  final String rulingPlanet;
  final String luckyColor;
  final int luckyNumber;
  final String headline;

  const RashiSummaryItem({
    required this.id,
    required this.nameGujarati,
    required this.nameEnglish,
    required this.symbolGujarati,
    required this.symbolEnglish,
    required this.order,
    required this.nameLetters,
    required this.rulingPlanet,
    required this.luckyColor,
    required this.luckyNumber,
    required this.headline,
  });

  IconData get icon {
    switch (id) {
      case 'mesh':
        return Icons.pets_outlined;
      case 'vrishabh':
        return Icons.circle_outlined;
      case 'mithun':
        return Icons.people_outline;
      case 'kark':
        return Icons.water_drop_outlined;
      case 'simha':
        return Icons.wb_sunny_outlined;
      case 'kanya':
        return Icons.spa_outlined;
      case 'tula':
        return Icons.balance_outlined;
      case 'vrishchik':
        return Icons.bug_report_outlined;
      case 'dhan':
        return Icons.navigation_outlined;
      case 'makar':
        return Icons.terrain_outlined;
      case 'kumbh':
        return Icons.waves_outlined;
      case 'meen':
        return Icons.water_outlined;
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  factory RashiSummaryItem.fromJson(Map<String, dynamic> json) {
    final rawLetters = json['name_letters'] as List<dynamic>? ?? [];
    return RashiSummaryItem(
      id: json['id'] as String? ?? '',
      nameGujarati: json['name_gujarati'] as String? ?? '',
      nameEnglish: json['name_english'] as String? ?? '',
      symbolGujarati: json['symbol_gujarati'] as String? ?? '',
      symbolEnglish: json['symbol_english'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 1,
      nameLetters: rawLetters.map((e) => e.toString()).toList(),
      rulingPlanet: json['ruling_planet'] as String? ?? '',
      luckyColor: json['lucky_color'] as String? ?? '',
      luckyNumber: (json['lucky_number'] as num?)?.toInt() ?? 1,
      headline: json['headline'] as String? ?? '',
    );
  }
}

class RashiDetail {
  final String id;
  final String nameGujarati;
  final String nameEnglish;
  final String symbolGujarati;
  final String symbolEnglish;
  final int order;
  final String dateRange;
  final RashiPeriod period;
  final String periodLabelGujarati;
  final String headline;
  final List<RashiAspect> aspects;
  final RashiLucky lucky;

  const RashiDetail({
    required this.id,
    required this.nameGujarati,
    required this.nameEnglish,
    required this.symbolGujarati,
    required this.symbolEnglish,
    required this.order,
    required this.dateRange,
    required this.period,
    required this.periodLabelGujarati,
    required this.headline,
    required this.aspects,
    required this.lucky,
  });

  factory RashiDetail.fromJson(Map<String, dynamic> json) {
    final rawAspects = json['aspects'] as List<dynamic>? ?? [];
    final periodStr = json['period'] as String? ?? 'today';
    final pEnum = RashiPeriod.values.firstWhere(
      (e) => e.key == periodStr,
      orElse: () => RashiPeriod.today,
    );

    return RashiDetail(
      id: json['id'] as String? ?? '',
      nameGujarati: json['name_gujarati'] as String? ?? '',
      nameEnglish: json['name_english'] as String? ?? '',
      symbolGujarati: json['symbol_gujarati'] as String? ?? '',
      symbolEnglish: json['symbol_english'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 1,
      dateRange: json['date_range'] as String? ?? '',
      period: pEnum,
      periodLabelGujarati: json['period_label_gujarati'] as String? ?? 'આજનું રાશિફળ',
      headline: json['headline'] as String? ?? '',
      aspects: rawAspects.map((e) => RashiAspect.fromJson(e as Map<String, dynamic>)).toList(),
      lucky: RashiLucky.fromJson(json['lucky'] as Map<String, dynamic>? ?? {}),
    );
  }
}
