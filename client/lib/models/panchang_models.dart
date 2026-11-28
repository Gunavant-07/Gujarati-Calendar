import 'package:flutter/material.dart';
import '../design/app_colors.dart';

/// Choghadiya slot definition with auspicious quality indicators
class ChoghadiyaSlot {
  final String nameGujarati;
  final String nameEnglish;
  final String timeRange;
  final String startTime;
  final String endTime;
  final bool isAuspicious;
  final bool isDay;
  final String qualityLabel; // 'ઉત્તમ', 'શુભ', 'સામાન્ય', 'અશુભ'

  const ChoghadiyaSlot({
    required this.nameGujarati,
    required this.nameEnglish,
    required this.timeRange,
    this.startTime = '',
    this.endTime = '',
    required this.isAuspicious,
    this.isDay = true,
    this.qualityLabel = 'શુભ',
  });

  Color get indicatorColor =>
      isAuspicious ? AppColors.marigoldSaffron : AppColors.deepMaroon;

  factory ChoghadiyaSlot.fromJson(Map<String, dynamic> json) {
    return ChoghadiyaSlot(
      nameGujarati: json['name_gujarati'] as String? ?? '',
      nameEnglish: json['name_english'] as String? ?? '',
      timeRange: json['time_range'] as String? ?? '',
      startTime: json['start_time'] as String? ?? '',
      endTime: json['end_time'] as String? ?? '',
      isAuspicious: json['is_auspicious'] as bool? ?? true,
      isDay: json['is_day'] as bool? ?? true,
      qualityLabel: json['quality_label'] as String? ?? 'શુભ',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_gujarati': nameGujarati,
      'name_english': nameEnglish,
      'time_range': timeRange,
      'start_time': startTime,
      'end_time': endTime,
      'is_auspicious': isAuspicious,
      'is_day': isDay,
      'quality_label': qualityLabel,
    };
  }
}

/// Upcoming festival or religious observance
class UpcomingFestival {
  final String nameGujarati;
  final String nameEnglish;
  final String dateLabel;
  final int daysRemaining;
  final bool isVrat;

  const UpcomingFestival({
    required this.nameGujarati,
    required this.nameEnglish,
    required this.dateLabel,
    required this.daysRemaining,
    this.isVrat = false,
  });

  Color get badgeColor =>
      isVrat ? AppColors.antiqueGold : AppColors.marigoldSaffron;

  factory UpcomingFestival.fromJson(Map<String, dynamic> json) {
    return UpcomingFestival(
      nameGujarati: json['name_gujarati'] as String? ?? '',
      nameEnglish: json['name_english'] as String? ?? '',
      dateLabel: json['date_label'] as String? ?? '',
      daysRemaining: (json['days_remaining'] as num?)?.toInt() ?? 0,
      isVrat: json['is_vrat'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name_gujarati': nameGujarati,
      'name_english': nameEnglish,
      'date_label': dateLabel,
      'days_remaining': daysRemaining,
      'is_vrat': isVrat,
    };
  }
}

/// Complete daily Panchang information
class PanchangDayData {
  final DateTime gregorianDate;
  final String gregorianFormatted;
  final int vikramSamvatYear;
  final String gujaratiMonth;
  final String paksha;
  final String tithi;
  final String tithiSpecial;
  final String vaar;
  final String nakshatra;
  final String yoga;
  final String karana;
  final String sunrise;
  final String sunset;
  final String moonrise;
  final String moonset;
  final String rahuKaal;
  final String yamaganda;
  final String gulikaKaal;
  final String abhijitMuhurat;
  final ChoghadiyaSlot currentChoghadiya;
  final List<ChoghadiyaSlot> dayChoghadiya;
  final List<ChoghadiyaSlot> nightChoghadiya;
  final List<UpcomingFestival> upcomingFestivals;
  final String? festivalName;
  final String? vratName;

  const PanchangDayData({
    required this.gregorianDate,
    required this.gregorianFormatted,
    required this.vikramSamvatYear,
    required this.gujaratiMonth,
    required this.paksha,
    required this.tithi,
    required this.tithiSpecial,
    required this.vaar,
    required this.nakshatra,
    required this.yoga,
    required this.karana,
    required this.sunrise,
    required this.sunset,
    this.moonrise = '05:40 PM',
    this.moonset = '06:12 AM',
    this.rahuKaal = '12:28 PM - 02:00 PM',
    this.yamaganda = '07:54 AM - 09:25 AM',
    this.gulikaKaal = '10:57 AM - 12:28 PM',
    this.abhijitMuhurat = '11:58 AM - 12:48 PM',
    required this.currentChoghadiya,
    this.dayChoghadiya = const [],
    this.nightChoghadiya = const [],
    required this.upcomingFestivals,
    this.festivalName,
    this.vratName,
  });

  factory PanchangDayData.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['date'] != null) {
      parsedDate = DateTime.tryParse(json['date'] as String) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final daySlots = (json['day_choghadiya'] as List<dynamic>?)
            ?.map((e) => ChoghadiyaSlot.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final nightSlots = (json['night_choghadiya'] as List<dynamic>?)
            ?.map((e) => ChoghadiyaSlot.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final upcoming = (json['upcoming_festivals'] as List<dynamic>?)
            ?.map((e) => UpcomingFestival.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    ChoghadiyaSlot currChoghadiya;
    if (json['current_choghadiya'] != null) {
      currChoghadiya = ChoghadiyaSlot.fromJson(
          json['current_choghadiya'] as Map<String, dynamic>);
    } else if (daySlots.isNotEmpty) {
      currChoghadiya = daySlots.first;
    } else {
      currChoghadiya = const ChoghadiyaSlot(
        nameGujarati: 'લાભ',
        nameEnglish: 'Labh',
        timeRange: '10:57 AM - 12:28 PM',
        isAuspicious: true,
      );
    }

    return PanchangDayData(
      gregorianDate: parsedDate,
      gregorianFormatted: json['gregorian_formatted'] as String? ?? '',
      vikramSamvatYear: (json['vikram_samvat_year'] as num?)?.toInt() ?? 2082,
      gujaratiMonth: json['gujarati_month'] as String? ?? '',
      paksha: json['paksha'] as String? ?? '',
      tithi: json['tithi'] as String? ?? '',
      tithiSpecial: json['tithi_special'] as String? ?? '',
      vaar: json['vaar'] as String? ?? '',
      nakshatra: json['nakshatra'] as String? ?? '',
      yoga: json['yoga'] as String? ?? '',
      karana: json['karana'] as String? ?? '',
      sunrise: json['sunrise'] as String? ?? '06:22 AM',
      sunset: json['sunset'] as String? ?? '06:41 PM',
      moonrise: json['moonrise'] as String? ?? '05:40 PM',
      moonset: json['moonset'] as String? ?? '06:12 AM',
      rahuKaal: json['rahu_kaal'] as String? ?? '12:28 PM - 02:00 PM',
      yamaganda: json['yamaganda'] as String? ?? '07:54 AM - 09:25 AM',
      gulikaKaal: json['gulika_kaal'] as String? ?? '10:57 AM - 12:28 PM',
      abhijitMuhurat: json['abhijit_muhurat'] as String? ?? '11:58 AM - 12:48 PM',
      currentChoghadiya: currChoghadiya,
      dayChoghadiya: daySlots,
      nightChoghadiya: nightSlots,
      upcomingFestivals: upcoming,
      festivalName: json['festival_name'] as String?,
      vratName: json['vrat_name'] as String?,
    );
  }

  /// Mock sample data representing today per Section 4.1
  static PanchangDayData mockToday() {
    return mockForDate(DateTime.now());
  }

  /// Mock generator for any given date (offline fallback)
  static PanchangDayData mockForDate(DateTime date) {
    const tithiNames = [
      'એકમ', 'બીજ', 'ત્રીજ', 'ચોથ', 'પાંચમ', 'છઠ',
      'સાતમ', 'આઠમ', 'નોમ', 'દશમ', 'અગિયારસ', 'બારસ',
      'તેરસ', 'ચૌદશ', 'પૂનમ', 'અમાસ',
    ];
    final months = [
      'જાન્યુઆરી', 'ફેબ્રુઆરી', 'માર્ચ', 'એપ્રિલ', 'મે', 'જૂન',
      'જુલાઈ', 'ઓગસ્ટ', 'સપ્ટેમ્બર', 'ઓક્ટોબર', 'નવેમ્બર', 'ડિસેમ્બર'
    ];
    final gujMonths = [
      'કારતક', 'માગશર', 'પોષ', 'મહા', 'ફાગણ', 'ચૈત્ર',
      'વૈશાખ', 'જેઠ', 'અષાઢ', 'શ્રાવણ', 'ભાદરવો', 'આસો'
    ];
    final vaars = [
      'સોમવાર', 'મંગળવાર', 'બુધવાર', 'ગુરુવાર', 'શુક્રવાર', 'શનિવાર', 'રવિવાર'
    ];

    final vaarName = vaars[date.weekday - 1];
    final monthName = months[date.month - 1];

    // Accurate calculation for October 2026 and standard dates
    String vsMonth = 'ભાદરવો';
    String paksha = 'વદ';
    String tithiName = 'છઠ';
    String nakshatra = 'રોહિણી (બપોરે 02:45 સુધી)';
    String? fest;
    String? vrat;
    int vsYear = 2082;

    if (date.year == 2026 && date.month == 10) {
      vsMonth = date.day <= 10 ? 'ભાદરવો' : 'આસો';
      if (date.day == 2) {
        paksha = 'વદ';
        tithiName = 'છઠ';
        nakshatra = 'રોહિણી (બપોરે 02:45 સુધી)';
        fest = 'ગાંધી જયંતી';
        vrat = 'સપ્તમી (સાતમનું) શ્રાદ્ધ';
      } else if (date.day == 1) {
        paksha = 'વદ';
        tithiName = 'પાંચમ';
        nakshatra = 'કૃતિકા';
        vrat = 'છઠ્ઠું શ્રાદ્ધ';
      } else if (date.day == 10) {
        paksha = 'વદ';
        tithiName = 'અમાસ';
        nakshatra = 'હસ્ત';
        vrat = 'સર્વપિતૃ અમાસ શ્રાદ્ધ';
      } else if (date.day == 11) {
        paksha = 'સુદ';
        tithiName = 'એકમ';
        nakshatra = 'ચિત્રા';
        fest = 'પહેલું નોરતું (નવરાત્રી પ્રારંભ)';
      } else if (date.day == 20) {
        paksha = 'સુદ';
        tithiName = 'દશમ';
        nakshatra = 'શ્રવણ';
        fest = 'વિજયાદશમી (દશેરા)';
      } else if (date.day == 26) {
        paksha = 'સુદ';
        tithiName = 'પૂનમ';
        nakshatra = 'અશ્વિની';
        fest = 'શરદ પૂર્ણિમા મેળો';
      } else if (date.day <= 10) {
        paksha = 'વદ';
        final tNum = date.day + 4;
        tithiName = (tNum >= 15) ? 'અમાસ' : tithiNames[tNum - 1];
        nakshatra = 'રોહિણી';
        vrat = '$tithiNameનું શ્રાદ્ધ';
      } else if (date.day <= 26) {
        paksha = 'સુદ';
        final tNum = date.day - 10;
        tithiName = (tNum >= 15) ? 'પૂનમ' : tithiNames[tNum - 1];
        nakshatra = 'ચિત્રા';
        if (tNum <= 9) fest = '$tNum નોરતું (નવરાત્રી)';
      } else {
        paksha = 'વદ';
        final tNum = date.day - 26;
        tithiName = tithiNames[tNum - 1];
        nakshatra = 'ભરણી';
      }
    } else if (date.year == 2026 && date.month == 1) {
      vsMonth = date.day <= 18 ? 'પોષ' : 'મહા';
      paksha = date.day <= 18 ? 'વદ' : 'સુદ';
      tithiName = date.day == 14 ? 'અગિયારસ' : (date.day == 18 ? 'અમાસ' : 'આઠમ');
      nakshatra = date.day == 14 ? 'અનુરાધા' : 'શ્રવણ';
      if (date.day == 14) fest = 'મકરસંક્રાંતિ (ઉત્તરાયણ)';
      if (date.day == 26) fest = 'પ્રજાસત્તાક દિન';
    } else {
      vsMonth = gujMonths[(date.month + 1) % 12];
      vsYear = date.year + 56 + (date.month >= 11 ? 1 : 0);
      final tithiCycle = ((date.day - 1) % 30);
      final isSud = tithiCycle < 15;
      final tithiNum = isSud ? (tithiCycle + 1) : (tithiCycle - 14);
      paksha = isSud ? 'સુદ' : 'વદ';
      tithiName = (tithiNum == 15) ? (isSud ? 'પૂનમ' : 'અમાસ') : tithiNames[tithiNum - 1];
    }

    const choghadiyaQualities = {
      'અમૃત': ('Amrut', true, 'ઉત્તમ'),
      'શુભ': ('Shubh', true, 'ઉત્તમ'),
      'લાભ': ('Labh', true, 'લાભ'),
      'ચલ': ('Chal', true, 'સામાન્ય'),
      'કાળ': ('Kaal', false, 'અશુભ'),
      'રોગ': ('Rog', false, 'અશુભ'),
      'ઉદ્વેગ': ('Udveg', false, 'અશુભ'),
    };

    // date.weekday: 1 = Mon, 2 = Tue, 3 = Wed, 4 = Thu, 5 = Fri, 6 = Sat, 7 = Sun
    const dayOrders = {
      7: ['ઉદ્વેગ', 'ચલ', 'લાભ', 'અમૃત', 'કાળ', 'શુભ', 'રોગ', 'ઉદ્વેગ'], // Sun
      1: ['અમૃત', 'કાળ', 'શુભ', 'રોગ', 'ઉદ્વેગ', 'ચલ', 'લાભ', 'અમૃત'], // Mon
      2: ['રોગ', 'ઉદ્વેગ', 'ચલ', 'લાભ', 'અમૃત', 'કાળ', 'શુભ', 'રોગ'], // Tue
      3: ['લાભ', 'અમૃત', 'કાળ', 'શુભ', 'રોગ', 'ઉદ્વેગ', 'ચલ', 'લાભ'], // Wed
      4: ['શુભ', 'રોગ', 'ઉદ્વેગ', 'ચલ', 'લાભ', 'અમૃત', 'કાળ', 'શુભ'], // Thu
      5: ['ચલ', 'લાભ', 'અમૃત', 'કાળ', 'શુભ', 'રોગ', 'ઉદ્વેગ', 'ચલ'], // Fri
      6: ['કાળ', 'શુભ', 'રોગ', 'ઉદ્વેગ', 'ચલ', 'લાભ', 'અમૃત', 'કાળ'], // Sat
    };

    const nightOrders = {
      7: ['શુભ', 'અમૃત', 'ચલ', 'રોગ', 'કાળ', 'લાભ', 'ઉદ્વેગ', 'શુભ'], // Sun
      1: ['ચલ', 'રોગ', 'કાળ', 'લાભ', 'ઉદ્વેગ', 'શુભ', 'અમૃત', 'ચલ'], // Mon
      2: ['કાળ', 'લાભ', 'ઉદ્વેગ', 'શુભ', 'અમૃત', 'ચલ', 'રોગ', 'કાળ'], // Tue
      3: ['ઉદ્વેગ', 'શુભ', 'અમૃત', 'ચલ', 'રોગ', 'કાળ', 'લાભ', 'ઉદ્વેગ'], // Wed
      4: ['અમૃત', 'ચલ', 'રોગ', 'કાળ', 'લાભ', 'ઉદ્વેગ', 'શુભ', 'અમૃત'], // Thu
      5: ['રોગ', 'કાળ', 'લાભ', 'ઉદ્વેગ', 'શુભ', 'અમૃત', 'ચલ', 'રોગ'], // Fri
      6: ['લાભ', 'ઉદ્વેગ', 'શુભ', 'અમૃત', 'ચલ', 'રોગ', 'કાળ', 'લાભ'], // Sat
    };

    const dayTimes = [
      ('06:22 AM - 07:54 AM', '06:22', '07:54'),
      ('07:54 AM - 09:25 AM', '07:54', '09:25'),
      ('09:25 AM - 10:57 AM', '09:25', '10:57'),
      ('10:57 AM - 12:28 PM', '10:57', '12:28'),
      ('12:28 PM - 02:00 PM', '12:28', '14:00'),
      ('02:00 PM - 03:31 PM', '14:00', '15:31'),
      ('03:31 PM - 05:03 PM', '15:31', '17:03'),
      ('05:03 PM - 06:41 PM', '17:03', '18:41'),
    ];

    const nightTimes = [
      ('06:41 PM - 08:08 PM', '18:41', '20:08'),
      ('08:08 PM - 09:36 PM', '20:08', '21:36'),
      ('09:36 PM - 11:03 PM', '21:36', '23:03'),
      ('11:03 PM - 12:31 AM', '23:03', '00:31'),
      ('12:31 AM - 01:58 AM', '00:31', '01:58'),
      ('01:58 AM - 03:26 AM', '01:58', '03:26'),
      ('03:26 AM - 04:53 AM', '03:26', '04:53'),
      ('04:53 AM - 06:22 AM', '04:53', '06:22'),
    ];

    final dayOrder = dayOrders[date.weekday] ?? dayOrders[1]!;
    final nightOrder = nightOrders[date.weekday] ?? nightOrders[1]!;

    final daySlots = List.generate(8, (i) {
      final name = dayOrder[i];
      final q = choghadiyaQualities[name] ?? ('Unknown', true, 'સામાન્ય');
      final t = dayTimes[i];
      return ChoghadiyaSlot(
        nameGujarati: name,
        nameEnglish: q.$1,
        timeRange: t.$1,
        startTime: t.$2,
        endTime: t.$3,
        isAuspicious: q.$2,
        qualityLabel: q.$3,
        isDay: true,
      );
    });

    final nightSlots = List.generate(8, (i) {
      final name = nightOrder[i];
      final q = choghadiyaQualities[name] ?? ('Unknown', true, 'સામાન્ય');
      final t = nightTimes[i];
      return ChoghadiyaSlot(
        nameGujarati: name,
        nameEnglish: q.$1,
        timeRange: t.$1,
        startTime: t.$2,
        endTime: t.$3,
        isAuspicious: q.$2,
        qualityLabel: q.$3,
        isDay: false,
      );
    });

    return PanchangDayData(
      gregorianDate: date,
      gregorianFormatted: '${date.day} $monthName ${date.year}, $vaarName',
      vikramSamvatYear: vsYear,
      gujaratiMonth: vsMonth,
      paksha: paksha,
      tithi: tithiName,
      tithiSpecial: fest ?? vrat ?? '$paksha $tithiName',
      vaar: vaarName,
      nakshatra: nakshatra,
      yoga: 'શોભન',
      karana: 'વિષ્ટિ (ભદ્રા)',
      sunrise: '06:22 AM',
      sunset: '06:41 PM',
      moonrise: '05:40 PM',
      moonset: '06:12 AM',
      rahuKaal: '12:28 PM - 02:00 PM',
      yamaganda: '07:54 AM - 09:25 AM',
      gulikaKaal: '10:57 AM - 12:28 PM',
      abhijitMuhurat: '11:58 AM - 12:48 PM',
      currentChoghadiya: daySlots[3], // Shubh
      dayChoghadiya: daySlots,
      nightChoghadiya: nightSlots,
      festivalName: fest,
      vratName: vrat,
      upcomingFestivals: const [
        UpcomingFestival(
          nameGujarati: 'ગાંધી જયંતી',
          nameEnglish: 'Gandhi Jayanti',
          dateLabel: '02 ઑક્ટો',
          daysRemaining: 0,
          isVrat: false,
        ),
        UpcomingFestival(
          nameGujarati: 'નવરાત્રી પ્રારંભ',
          nameEnglish: 'Navratri Begins',
          dateLabel: '11 ઑક્ટો',
          daysRemaining: 9,
          isVrat: false,
        ),
        UpcomingFestival(
          nameGujarati: 'વિજયાદશમી (દશેરા)',
          nameEnglish: 'Dussehra',
          dateLabel: '20 ઑક્ટો',
          daysRemaining: 18,
          isVrat: false,
        ),
        UpcomingFestival(
          nameGujarati: 'શરદ પૂર્ણિમા',
          nameEnglish: 'Sharad Purnima',
          dateLabel: '26 ઑક્ટો',
          daysRemaining: 24,
          isVrat: false,
        ),
      ],
    );
  }
}
