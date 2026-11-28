import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/rashi_models.dart';

/// Service for fetching Rashi (Zodiac) horoscope & astrological details with offline fallback.
class RashiApiService {
  final String baseUrl;
  final http.Client _client;

  RashiApiService({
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
        return 'http://10.0.2.2:8000/api/v1';
      }
    } catch (_) {}
    return 'http://localhost:8000/api/v1';
  }

  /// Get list of all 12 Rashis
  Future<List<RashiSummaryItem>> getAllRashis() async {
    final uri = Uri.parse('$baseUrl/rashi');
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final rawList = data['rashis'] as List<dynamic>? ?? [];
        return rawList.map((e) => RashiSummaryItem.fromJson(e as Map<String, dynamic>)).toList();
      }
    } catch (_) {}
    return _offlineRashis;
  }

  /// Get detailed horoscope for a specific Rashi
  Future<RashiDetail> getRashiDetail({
    required String rashiId,
    RashiPeriod period = RashiPeriod.today,
  }) async {
    final uri = Uri.parse('$baseUrl/rashi/$rashiId?period=${period.key}');
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return RashiDetail.fromJson(data);
      }
    } catch (_) {}
    return _getOfflineDetail(rashiId, period);
  }

  static final List<RashiSummaryItem> _offlineRashis = [
    const RashiSummaryItem(
      id: 'mesh',
      nameGujarati: 'મેષ',
      nameEnglish: 'Aries',
      symbolGujarati: 'ઘેટું (મેષ)',
      symbolEnglish: 'Ram',
      order: 1,
      nameLetters: ['અ', 'લ', 'ઈ'],
      rulingPlanet: 'મંગળ',
      luckyColor: 'લાલ / કેસરી',
      luckyNumber: 9,
      headline: 'આજનો દિવસ ઉત્સાહ અને નવી તકોથી ભરેલો રહેશે. માન-સન્માન વધશે.',
    ),
    const RashiSummaryItem(
      id: 'vrishabh',
      nameGujarati: 'વૃષભ',
      nameEnglish: 'Taurus',
      symbolGujarati: 'બળદ (વૃષભ)',
      symbolEnglish: 'Bull',
      order: 2,
      nameLetters: ['બ', 'વ', 'ઉ'],
      rulingPlanet: 'શુક્ર',
      luckyColor: 'સફેદ / ચમકતો ગુલાબી',
      luckyNumber: 6,
      headline: 'કલા અને ભૌતિક સુખ-સગવડોમાં વૃદ્ધિ થશે. આર્થિક લાભનો યોગ છે.',
    ),
    const RashiSummaryItem(
      id: 'mithun',
      nameGujarati: 'મિથુન',
      nameEnglish: 'Gemini',
      symbolGujarati: 'જોડકું (મિથુન)',
      symbolEnglish: 'Twins',
      order: 3,
      nameLetters: ['ક', 'છ', 'ઘ'],
      rulingPlanet: 'બુધ',
      luckyColor: 'લીલો / પોપટી',
      luckyNumber: 5,
      headline: 'વાણી અને બુદ્ધિ ચાતુર્યથી તમામ મુશ્કેલ કાર્યો સરળ બનશે.',
    ),
    const RashiSummaryItem(
      id: 'kark',
      nameGujarati: 'કર્ક',
      nameEnglish: 'Cancer',
      symbolGujarati: 'કરચલો (કર્ક)',
      symbolEnglish: 'Crab',
      order: 4,
      nameLetters: ['ડ', 'હ'],
      rulingPlanet: 'ચંદ્ર',
      luckyColor: 'મોતીયો સફેદ / ચાંદી',
      luckyNumber: 2,
      headline: 'માનસિક શાંતિ અને આધ્યાત્મિક અનુભૂતિ થશે. માતાના આશીર્વાદ મળશે.',
    ),
    const RashiSummaryItem(
      id: 'simha',
      nameGujarati: 'સિંહ',
      nameEnglish: 'Leo',
      symbolGujarati: 'સિંહ',
      symbolEnglish: 'Lion',
      order: 5,
      nameLetters: ['મ', 'ટ'],
      rulingPlanet: 'સૂર્ય',
      luckyColor: 'સોનેરી / નારંગી',
      luckyNumber: 1,
      headline: 'નેતૃત્વ શક્તિ ખીલી ઊઠશે. સમાજમાં માન અને પ્રતિષ્ઠા વધશે.',
    ),
    const RashiSummaryItem(
      id: 'kanya',
      nameGujarati: 'કન્યા',
      nameEnglish: 'Virgo',
      symbolGujarati: 'કન્યા',
      symbolEnglish: 'Maiden',
      order: 6,
      nameLetters: ['પ', 'ઠ', 'ણ'],
      rulingPlanet: 'બુધ',
      luckyColor: 'ઘેરો લીલો / બદામી',
      luckyNumber: 5,
      headline: 'બારીકાઈભર્યું કામ સચોટતાથી પૂર્ણ થશે. આયોજનમાં સફળતા મળશે.',
    ),
    const RashiSummaryItem(
      id: 'tula',
      nameGujarati: 'તુલા',
      nameEnglish: 'Libra',
      symbolGujarati: 'ત્રાજવું (તુલા)',
      symbolEnglish: 'Scales',
      order: 7,
      nameLetters: ['ર', 'ત'],
      rulingPlanet: 'શુક્ર',
      luckyColor: 'આકાશી વાદળી / સફેદ',
      luckyNumber: 6,
      headline: 'જીવનમાં સંતુલન જળવાશે. ભાગીદારી અને સંબંધોમાં મધુરતા રહેશે.',
    ),
    const RashiSummaryItem(
      id: 'vrishchik',
      nameGujarati: 'વૃશ્ચિક',
      nameEnglish: 'Scorpio',
      symbolGujarati: 'વીંછી (વૃશ્ચિક)',
      symbolEnglish: 'Scorpion',
      order: 8,
      nameLetters: ['ન', 'ય'],
      rulingPlanet: 'મંગળ',
      luckyColor: 'ઘેરો લાલ / મરૂન',
      luckyNumber: 9,
      headline: 'દ્રઢ મનોબળથી અવરોધો પાર કરી શકશો. સંશોધનમાં સફળતા મળશે.',
    ),
    const RashiSummaryItem(
      id: 'dhan',
      nameGujarati: 'ધન',
      nameEnglish: 'Sagittarius',
      symbolGujarati: 'ધનુર્ધારી (ધન)',
      symbolEnglish: 'Archer',
      order: 9,
      nameLetters: ['ભ', 'ધ', 'ફ', 'ઢ'],
      rulingPlanet: 'ગુરુ',
      luckyColor: 'પીળો / કેસરિયો',
      luckyNumber: 3,
      headline: 'નસીબનો સાથ મળશે. ગુરુકૃપા અને વડીલોના આશીર્વાદ ફળશે.',
    ),
    const RashiSummaryItem(
      id: 'makar',
      nameGujarati: 'મકર',
      nameEnglish: 'Capricorn',
      symbolGujarati: 'મગર / હરણ (મકર)',
      symbolEnglish: 'Goat',
      order: 10,
      nameLetters: ['ખ', 'જ'],
      rulingPlanet: 'શનિ',
      luckyColor: 'વાદળી / કાળો',
      luckyNumber: 8,
      headline: 'સખત પરિશ્રમનું મીઠું ફળ મળશે. વ્યવહારુ વલણથી સફળતા મળશે.',
    ),
    const RashiSummaryItem(
      id: 'kumbh',
      nameGujarati: 'કુંભ',
      nameEnglish: 'Aquarius',
      symbolGujarati: 'ઘડો (કુંભ)',
      symbolEnglish: 'Water Bearer',
      order: 11,
      nameLetters: ['ગ', 'શ', 'સ', 'ષ'],
      rulingPlanet: 'શનિ',
      luckyColor: 'જાંબલી / વાદળી',
      luckyNumber: 8,
      headline: 'નવીનતમ વિચારો અને સામાજિક કાર્યોમાં રુચિ વધશે. મિત્રોનો સાથ મળશે.',
    ),
    const RashiSummaryItem(
      id: 'meen',
      nameGujarati: 'મીન',
      nameEnglish: 'Pisces',
      symbolGujarati: 'માછલી (મીન)',
      symbolEnglish: 'Fishes',
      order: 12,
      nameLetters: ['દ', 'ચ', 'ઝ', 'થ'],
      rulingPlanet: 'ગુરુ',
      luckyColor: 'પીળો / કેસરી',
      luckyNumber: 3,
      headline: 'કલ્પનાશક્તિ અને અંતઃપ્રેરણા પ્રબળ બનશે. ધાર્મિક કાર્યોમાં આનંદ મળશે.',
    ),
  ];

  static RashiDetail _getOfflineDetail(String rashiId, RashiPeriod period) {
    final summary = _offlineRashis.firstWhere(
      (r) => r.id == rashiId,
      orElse: () => _offlineRashis.first,
    );

    return RashiDetail(
      id: summary.id,
      nameGujarati: summary.nameGujarati,
      nameEnglish: summary.nameEnglish,
      symbolGujarati: summary.symbolGujarati,
      symbolEnglish: summary.symbolEnglish,
      order: summary.order,
      dateRange: 'સમગ્ર વર્ષ',
      period: period,
      periodLabelGujarati: '${period.labelGujarati} રાશિફળ',
      headline: summary.headline,
      aspects: const [
        RashiAspect(category: 'સામાન્ય', categoryEn: 'General', score: 85, prediction: 'આત્મવિશ્વાસ ઉચ્ચ સ્તરે રહેશે. અટકેલા સરકારી કાર્યો પૂર્ણ થવાની શક્યતા છે.'),
        RashiAspect(category: 'કારકિર્દી / વ્યવસાય', categoryEn: 'Career', score: 88, prediction: 'સહકર્મીઓનો સહયોગ મળશે. વ્યાપારમાં નવા ઓર્ડરથી મોટો લાભ થશે.'),
        RashiAspect(category: 'આરોગ્ય', categoryEn: 'Health', score: 80, prediction: 'નિયમિત પ્રાણાયામ અને સાત્વિક આહાર જાળવો. પ્રવાહી વધુ લેવું.'),
        RashiAspect(category: 'સંબંધો / પરિવાર', categoryEn: 'Relationships', score: 84, prediction: 'પરિવારમાં સુમેળ અને સ્નેહ રહેશે. જીવનસાથી સાથે મધુર સંવાદ જળવાશે.'),
      ],
      lucky: RashiLucky(
        luckyColor: summary.luckyColor,
        luckyColorEn: '',
        luckyNumber: summary.luckyNumber,
        luckyDay: 'શુભ વાર',
        luckyDayEn: '',
        rulingPlanet: summary.rulingPlanet,
        rulingPlanetEn: '',
        element: 'તત્વ',
        nameLetters: summary.nameLetters,
      ),
    );
  }
}
