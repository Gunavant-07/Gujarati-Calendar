import 'package:flutter/material.dart';
import '../../design/app_colors.dart';

enum RecurrenceType {
  solarDate,
  tithi,
}

enum ReminderFrequency {
  yearly,
  monthly,
  weekly,
  oneTime,
}

enum ReminderLeadTime {
  sameDay,
  oneDayBefore,
  threeDaysBefore,
}

/// Reminder Item model per docs/feature-spec.md Section 6 & docs/design-spec.md Section 4.8
class ReminderItem {
  final String id;
  final String userId;
  final String title;
  final String eventCategory;
  final RecurrenceType recurrenceType;
  final String? solarDate; // YYYY-MM-DD
  final String? tithiMonth; // e.g. ભાદરવો
  final String? tithiPaksha; // સુદ or વદ
  final String? tithiName; // અમાસ, એકાદશી
  final ReminderLeadTime leadTime;
  final ReminderFrequency frequency;
  final String timeStr;
  final String? notes;
  final String createdAt;
  final String? nextOccurrenceDate;
  final String? nextOccurrenceLabel;
  final bool isActive;

  const ReminderItem({
    required this.id,
    this.userId = 'default_user',
    required this.title,
    this.eventCategory = 'custom',
    required this.recurrenceType,
    this.solarDate,
    this.tithiMonth,
    this.tithiPaksha,
    this.tithiName,
    this.leadTime = ReminderLeadTime.sameDay,
    this.frequency = ReminderFrequency.yearly,
    this.timeStr = '08:00 AM',
    this.notes,
    required this.createdAt,
    this.nextOccurrenceDate,
    this.nextOccurrenceLabel,
    this.isActive = true,
  });

  bool get isTithiRecurrence => recurrenceType == RecurrenceType.tithi;

  String get recurrenceBadgeLabel =>
      isTithiRecurrence ? '🌙 તિથિ (Tithi)' : '📅 તારીખ (Date)';

  Color get badgeColor =>
      isTithiRecurrence ? AppColors.antiqueGold : AppColors.deepMaroon;

  factory ReminderItem.fromJson(Map<String, dynamic> json) {
    final recTypeStr = json['recurrence_type'] as String? ?? 'solar_date';
    final recType = recTypeStr == 'tithi'
        ? RecurrenceType.tithi
        : RecurrenceType.solarDate;

    final leadStr = json['lead_time'] as String? ?? 'same_day';
    final leadTime = switch (leadStr) {
      '1_day_before' => ReminderLeadTime.oneDayBefore,
      '3_days_before' => ReminderLeadTime.threeDaysBefore,
      _ => ReminderLeadTime.sameDay,
    };

    final freqStr = json['frequency'] as String? ?? 'yearly';
    final freq = switch (freqStr) {
      'monthly' => ReminderFrequency.monthly,
      'weekly' => ReminderFrequency.weekly,
      'one_time' => ReminderFrequency.oneTime,
      _ => ReminderFrequency.yearly,
    };

    return ReminderItem(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? 'default_user',
      title: json['title'] as String? ?? '',
      eventCategory: json['event_category'] as String? ?? 'custom',
      recurrenceType: recType,
      solarDate: json['solar_date'] as String?,
      tithiMonth: json['tithi_month'] as String?,
      tithiPaksha: json['tithi_paksha'] as String?,
      tithiName: json['tithi_name'] as String?,
      leadTime: leadTime,
      frequency: freq,
      timeStr: json['time_str'] as String? ?? '08:00 AM',
      notes: json['notes'] as String?,
      createdAt: json['created_at'] as String? ?? '',
      nextOccurrenceDate: json['next_occurrence_date'] as String?,
      nextOccurrenceLabel: json['next_occurrence_label'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'event_category': eventCategory,
      'recurrence_type':
          recurrenceType == RecurrenceType.tithi ? 'tithi' : 'solar_date',
      if (solarDate != null) 'solar_date': solarDate,
      if (tithiMonth != null) 'tithi_month': tithiMonth,
      if (tithiPaksha != null) 'tithi_paksha': tithiPaksha,
      if (tithiName != null) 'tithi_name': tithiName,
      'lead_time': switch (leadTime) {
        ReminderLeadTime.oneDayBefore => '1_day_before',
        ReminderLeadTime.threeDaysBefore => '3_days_before',
        ReminderLeadTime.sameDay => 'same_day',
      },
      'frequency': switch (frequency) {
        ReminderFrequency.monthly => 'monthly',
        ReminderFrequency.weekly => 'weekly',
        ReminderFrequency.oneTime => 'one_time',
        ReminderFrequency.yearly => 'yearly',
      },
      'time_str': timeStr,
      if (notes != null) 'notes': notes,
      'created_at': createdAt,
      if (nextOccurrenceDate != null)
        'next_occurrence_date': nextOccurrenceDate,
      if (nextOccurrenceLabel != null)
        'next_occurrence_label': nextOccurrenceLabel,
      'is_active': isActive,
    };
  }
}
