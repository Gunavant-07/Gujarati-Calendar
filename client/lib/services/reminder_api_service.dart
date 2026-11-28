import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/reminder_models.dart';

/// Service managing user reminders and push notifications
class ReminderApiService {
  final String baseUrl;
  final http.Client _client;
  final List<ReminderItem> _localFallbackStore = [];

  ReminderApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? _defaultBaseUrl,
        _client = client ?? http.Client() {
    _seedInitialReminders();
  }

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/v1';
      }
    } catch (_) {}
    return 'http://localhost:8000/api/v1';
  }

  void _seedInitialReminders() {
    if (_localFallbackStore.isNotEmpty) return;
    _localFallbackStore.addAll([
      ReminderItem(
        id: 'rem-1',
        title: 'દાદાજીનું શ્રાદ્ધ (Shraddh)',
        eventCategory: 'shraddh',
        recurrenceType: RecurrenceType.tithi,
        tithiMonth: 'ભાદરવો',
        tithiPaksha: 'વદ',
        tithiName: 'અમાસ',
        leadTime: ReminderLeadTime.oneDayBefore,
        frequency: ReminderFrequency.yearly,
        timeStr: '07:30 AM',
        createdAt: DateTime.now().toIso8601String(),
        nextOccurrenceDate: '2026-10-10',
        nextOccurrenceLabel: 'ભાદરવો વદ અમાસ (10/10)',
      ),
      ReminderItem(
        id: 'rem-2',
        title: 'ઇન્દિરા એકાદશી વ્રત',
        eventCategory: 'vrat',
        recurrenceType: RecurrenceType.tithi,
        tithiMonth: 'આસો',
        tithiPaksha: 'વદ',
        tithiName: 'અગિયારસ',
        leadTime: ReminderLeadTime.sameDay,
        frequency: ReminderFrequency.monthly,
        timeStr: '06:00 AM',
        createdAt: DateTime.now().toIso8601String(),
        nextOccurrenceDate: '2026-10-06',
        nextOccurrenceLabel: 'આસો વદ અગિયારસ (06/10)',
      ),
      ReminderItem(
        id: 'rem-3',
        title: 'જન્મદિવસ (Birthday)',
        eventCategory: 'birthday',
        recurrenceType: RecurrenceType.solarDate,
        solarDate: '2026-10-24',
        leadTime: ReminderLeadTime.sameDay,
        frequency: ReminderFrequency.yearly,
        timeStr: '08:00 AM',
        createdAt: DateTime.now().toIso8601String(),
        nextOccurrenceDate: '2026-10-24',
        nextOccurrenceLabel: '24/10/2026',
      ),
    ]);
  }

  /// Create a new reminder
  Future<ReminderItem?> createReminder(ReminderItem item) async {
    final uri = Uri.parse('$baseUrl/reminders');

    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(item.toJson()),
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final created = ReminderItem.fromJson(data);
        _localFallbackStore.insert(0, created);
        return created;
      }
    } catch (e) {
      debugPrint('Create Reminder API call failed ($e). Storing locally.');
    }

    // Local fallback
    _localFallbackStore.insert(0, item);
    return item;
  }

  /// List reminders grouped into upcoming, thisMonth, and later
  Future<({List<ReminderItem> upcoming, List<ReminderItem> thisMonth, List<ReminderItem> later})>
      getGroupedReminders({String userId = 'default_user'}) async {
    final uri = Uri.parse('$baseUrl/reminders').replace(queryParameters: {'user_id': userId});

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final rawUpcoming = data['upcoming'] as List<dynamic>? ?? [];
        final rawThisMonth = data['this_month'] as List<dynamic>? ?? [];
        final rawLater = data['later'] as List<dynamic>? ?? [];

        return (
          upcoming: rawUpcoming.map((e) => ReminderItem.fromJson(e as Map<String, dynamic>)).toList(),
          thisMonth: rawThisMonth.map((e) => ReminderItem.fromJson(e as Map<String, dynamic>)).toList(),
          later: rawLater.map((e) => ReminderItem.fromJson(e as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Get Reminders API call failed ($e). Using local fallback store.');
    }

    // Algorithmic local fallback
    final upcoming = <ReminderItem>[];
    final thisMonth = <ReminderItem>[];
    final later = <ReminderItem>[];

    final now = DateTime.now();
    for (final item in _localFallbackStore) {
      if (item.nextOccurrenceDate != null) {
        try {
          final dt = DateTime.parse(item.nextOccurrenceDate!);
          final diff = dt.difference(now).inDays;
          if (diff >= 0 && diff <= 7) {
            upcoming.add(item);
          } else if (dt.year == now.year && dt.month == now.month) {
            thisMonth.add(item);
          } else {
            later.add(item);
          }
        } catch (_) {
          later.add(item);
        }
      } else {
        later.add(item);
      }
    }

    return (upcoming: upcoming, thisMonth: thisMonth, later: later);
  }

  /// Delete a reminder by ID
  Future<bool> deleteReminder(String reminderId, {String userId = 'default_user'}) async {
    final uri = Uri.parse('$baseUrl/reminders/$reminderId').replace(queryParameters: {'user_id': userId});

    try {
      final response = await _client.delete(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        _localFallbackStore.removeWhere((item) => item.id == reminderId);
        return true;
      }
    } catch (e) {
      debugPrint('Delete Reminder API call failed ($e). Removing locally.');
    }

    _localFallbackStore.removeWhere((item) => item.id == reminderId);
    return true;
  }

  /// Register FCM push notification token
  Future<bool> registerFcmToken(String token, {String userId = 'default_user'}) async {
    final uri = Uri.parse('$baseUrl/notifications/register-token');
    try {
      final response = await _client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'user_id': userId,
          'fcm_token': token,
          'device_platform': 'android',
        }),
      ).timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('FCM Token registration error: $e');
      return false;
    }
  }
}
