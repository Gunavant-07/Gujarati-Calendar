import 'package:flutter/material.dart';
import '../../design/app_colors.dart';

/// Muhurat (auspicious timing) result model
/// per docs/feature-spec.md Section 4 and docs/design-spec.md Section 4.5
class MuhuratResult {
  final String eventType;       // e.g. 'Marriage'
  final String eventTypeGujarati; // e.g. 'લગ્ન મુહૂર્ત'
  final DateTime date;
  final String dateFormatted;   // '17 ઑક્ટો 2026 (Sat)'
  final String timeWindow;      // '07:12 AM – 09:48 AM'
  final String qualityTag;      // 'ઉત્તમ', 'શ્રેષ્ઠ', 'સારો'
  final String tithi;           // Tithi on that day
  final String nakshatra;
  final bool isHighlyAuspicious;

  const MuhuratResult({
    required this.eventType,
    required this.eventTypeGujarati,
    required this.date,
    required this.dateFormatted,
    required this.timeWindow,
    required this.qualityTag,
    required this.tithi,
    required this.nakshatra,
    this.isHighlyAuspicious = false,
  });

  factory MuhuratResult.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['date'] as String);
    } catch (_) {
      parsedDate = DateTime.now();
    }
    return MuhuratResult(
      eventType: json['event_type'] as String? ?? '',
      eventTypeGujarati: json['event_type_gujarati'] as String? ?? '',
      date: parsedDate,
      dateFormatted: json['date_formatted'] as String? ?? '',
      timeWindow: json['time_window'] as String? ?? '',
      qualityTag: json['quality_tag'] as String? ?? '',
      tithi: json['tithi'] as String? ?? '',
      nakshatra: json['nakshatra'] as String? ?? '',
      isHighlyAuspicious: json['is_highly_auspicious'] as bool? ?? false,
    );
  }

  /// Quality badge color per design tokens
  Color get qualityColor {
    switch (qualityTag) {
      case 'ઉત્તમ':
        return AppColors.marigoldSaffron;
      case 'શ્રેષ્ઠ':
        return AppColors.antiqueGold;
      default:
        return AppColors.charcoalInk;
    }
  }
}

/// The seven Muhurat event types per docs/feature-spec.md Section 4
class MuhuratEventType {
  final String key;
  final String labelGujarati;
  final String labelEnglish;
  final IconData icon;

  const MuhuratEventType({
    required this.key,
    required this.labelGujarati,
    required this.labelEnglish,
    required this.icon,
  });

  static const List<MuhuratEventType> all = [
    MuhuratEventType(
      key: 'marriage',
      labelGujarati: 'લગ્ન',
      labelEnglish: 'Marriage',
      icon: Icons.favorite_border,
    ),
    MuhuratEventType(
      key: 'griha_pravesh',
      labelGujarati: 'ગૃહ પ્રવેશ',
      labelEnglish: 'Griha Pravesh',
      icon: Icons.home_outlined,
    ),
    MuhuratEventType(
      key: 'vehicle',
      labelGujarati: 'વાહન',
      labelEnglish: 'Vehicle',
      icon: Icons.directions_car_outlined,
    ),
    MuhuratEventType(
      key: 'business',
      labelGujarati: 'વ્યવસાય',
      labelEnglish: 'Business',
      icon: Icons.store_outlined,
    ),
    MuhuratEventType(
      key: 'naming',
      labelGujarati: 'નામકરણ',
      labelEnglish: 'Naming',
      icon: Icons.child_care_outlined,
    ),
    MuhuratEventType(
      key: 'travel',
      labelGujarati: 'યાત્રા',
      labelEnglish: 'Travel',
      icon: Icons.flight_outlined,
    ),
    MuhuratEventType(
      key: 'engagement',
      labelGujarati: 'સગાઈ',
      labelEnglish: 'Engagement',
      icon: Icons.diamond_outlined,
    ),
  ];
}
