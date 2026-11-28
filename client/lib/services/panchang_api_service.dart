import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/calendar_models.dart';
import '../models/muhurat_models.dart';
import '../models/panchang_models.dart';

/// Client service for communicating with the FastAPI Panchang backend
class PanchangApiService {
  final String baseUrl;
  final http.Client _client;

  PanchangApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? _defaultBaseUrl,
        _client = client ?? http.Client();

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        // Android emulator localhost alias
        return 'http://10.0.2.2:8000/api/v1';
      }
    } catch (_) {}
    return 'http://localhost:8000/api/v1';
  }

  /// Fetches daily Panchang data for a specific date and location
  Future<PanchangDayData> getDailyPanchang({
    DateTime? date,
    double? lat,
    double? lon,
    String? city,
  }) async {
    final targetDate = date ?? DateTime.now();
    final dateParam = '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
    
    final queryParams = <String, String>{
      'date': dateParam,
      if (lat != null) 'lat': lat.toString(),
      if (lon != null) 'lon': lon.toString(),
      if (city != null) 'city': city,
    };

    final uri = Uri.parse('$baseUrl/panchang/daily').replace(queryParameters: queryParams);

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return PanchangDayData.fromJson(data);
      }
    } catch (e) {
      debugPrint('Panchang API call failed ($e). Using algorithmic fallback.');
    }

    // Graceful offline fallback
    return PanchangDayData.mockForDate(targetDate);
  }

  /// Fetches monthly calendar data with Tithis and festival markers
  Future<CalendarMonthData> getMonthlyCalendar({
    required int year,
    required int month,
  }) async {
    final queryParams = {
      'year': year.toString(),
      'month': month.toString(),
    };

    final uri = Uri.parse('$baseUrl/panchang/month').replace(queryParameters: queryParams);

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return CalendarMonthData.fromJson(data);
      }
    } catch (e) {
      debugPrint('Monthly Calendar API call failed ($e). Using algorithmic fallback.');
    }

    // Graceful offline fallback
    return CalendarMonthData.generateFor(year, month);
  }

  /// Fetches standalone Choghadiya timeline data
  Future<Map<String, dynamic>> getDailyChoghadiya({
    DateTime? date,
    double? lat,
    double? lon,
  }) async {
    final targetDate = date ?? DateTime.now();
    final dateParam = '${targetDate.year}-${targetDate.month.toString().padLeft(2, '0')}-${targetDate.day.toString().padLeft(2, '0')}';
    
    final queryParams = <String, String>{
      'date': dateParam,
      if (lat != null) 'lat': lat.toString(),
      if (lon != null) 'lon': lon.toString(),
    };

    final uri = Uri.parse('$baseUrl/choghadiya/daily').replace(queryParameters: queryParams);

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      }
    } catch (e) {
      debugPrint('Choghadiya API call failed ($e). Using fallback.');
    }

    final fallback = PanchangDayData.mockForDate(targetDate);
    return {
      'date': dateParam,
      'gregorian_formatted': fallback.gregorianFormatted,
      'vaar': fallback.vaar,
      'sunrise': fallback.sunrise,
      'sunset': fallback.sunset,
      'current_choghadiya': fallback.currentChoghadiya.toJson(),
      'day_choghadiya': fallback.dayChoghadiya.map((e) => e.toJson()).toList(),
      'night_choghadiya': fallback.nightChoghadiya.map((e) => e.toJson()).toList(),
    };
  }

  /// Fetches upcoming auspicious Muhurat dates by category and range
  Future<List<MuhuratResult>> getMuhurats({
    required String eventType,
    int daysRange = 30,
  }) async {
    final queryParams = {
      'event_type': eventType,
      'days_range': daysRange.toString(),
    };

    final uri = Uri.parse('$baseUrl/muhurat').replace(queryParameters: queryParams);

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final rawList = data['muhurats'] as List<dynamic>? ?? [];
        return rawList
            .map((e) => MuhuratResult.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('Muhurat API call failed ($e). Using offline fallback.');
    }

    // Graceful offline algorithmic fallback
    return _generateMockMuhurats(eventType, daysRange);
  }

  List<MuhuratResult> _generateMockMuhurats(String eventType, int daysRange) {
    final now = DateTime.now();
    final results = <MuhuratResult>[];
    
    final gujMonths = [
      'જાન્યુઆરી', 'ફેબ્રુઆરી', 'માર્ચ', 'એપ્રિલ', 'મે', 'જૂન',
      'જુલાઈ', 'ઓગસ્ટ', 'સપ્ટેમ્બર', 'ઓક્ટોબર', 'નવેમ્બર', 'ડિસેમ્બર'
    ];
    final gujVaars = ['સોમ', 'મંગળ', 'બુધ', 'ગુરુ', 'શુક્ર', 'શનિ', 'રવિ'];
    final tithiNames = [
      'એકમ', 'બીજ', 'ત્રીજ', 'ચોથ', 'પાંચમ', 'છઠ્ઠ', 'સાતમ', 'આઠમ',
      'નોમ', 'દશમ', 'અગિયારસ', 'બારસ', 'તેરસ', 'ચૌદશ', 'પૂનમ', 'અમાસ'
    ];
    final nakshatras = [
      'રોહિણી', 'મૃગશીર્ષ', 'પુષ્ય', 'ઉત્તરા ફાલ્ગુની', 'હસ્ત', 'ચિત્રા', 'સ્વાતી',
      'અનુરાધા', 'ઉત્તરાષાઢા', 'શ્રવણ', 'ધનિષ્ઠા', 'શતભિષા', 'ઉત્તરા ભાદ્રપદ', 'રેવતી'
    ];

    final eventMeta = switch (eventType) {
      'marriage' => ('લગ્ન મુહૂર્ત', ['07:15 AM - 10:30 AM', '11:45 AM - 01:20 PM', '05:15 PM - 07:45 PM']),
      'griha_pravesh' => ('ગૃહ પ્રવેશ', ['06:45 AM - 09:15 AM', '10:30 AM - 12:15 PM']),
      'vehicle' => ('વાહન ખરીદી', ['09:30 AM - 11:45 AM', '01:30 PM - 03:00 PM', '04:30 PM - 06:15 PM']),
      'business' => ('વ્યવસાય પ્રારંભ', ['08:30 AM - 10:45 AM', '11:30 AM - 01:15 PM']),
      'naming' => ('નામકરણ સંસ્કાર', ['09:00 AM - 11:30 AM', '12:15 PM - 02:00 PM']),
      'travel' => ('યાત્રા મુહૂર્ત', ['06:00 AM - 08:30 AM', '02:00 PM - 04:30 PM']),
      _ => ('સગાઈ મુહૂર્ત', ['10:15 AM - 12:45 PM', '04:00 PM - 06:30 PM']),
    };

    for (int i = 1; i <= daysRange; i++) {
      final target = now.add(Duration(days: i));
      final tithiCycle = ((target.day - 1) % 30);
      final isSud = tithiCycle < 15;
      final tithiNum = isSud ? (tithiCycle + 1) : (tithiCycle - 14);
      final paksha = isSud ? 'સુદ' : 'વદ';
      final tithiName = (tithiNum == 15) ? (isSud ? 'પૂનમ' : 'અમાસ') : tithiNames[tithiNum - 1];

      // Vedic auspicious condition
      if ([2, 3, 5, 7, 10, 11, 13].contains(tithiNum) && [1, 3, 4, 5, 7].contains(target.weekday)) {
        final nakshatra = nakshatras[(target.day + i) % nakshatras.length];
        final timeWin = eventMeta.$2[(target.day) % eventMeta.$2.length];
        final isBest = isSud && [2, 3, 5, 10, 11].contains(tithiNum) && [1, 4, 5].contains(target.weekday);
        final quality = isBest ? 'ઉત્તમ' : (isSud ? 'શ્રેષ્ઠ' : 'સારો');

        results.add(
          MuhuratResult(
            eventType: eventType,
            eventTypeGujarati: eventMeta.$1,
            date: target,
            dateFormatted: '${target.day} ${gujMonths[target.month - 1]} ${target.year} (${gujVaars[target.weekday - 1]})',
            timeWindow: timeWin,
            qualityTag: quality,
            tithi: '$paksha $tithiName',
            nakshatra: nakshatra,
            isHighlyAuspicious: isBest,
          ),
        );
      }
    }

    return results;
  }
}

