import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/festival_models.dart';

/// Service for fetching festivals and holidays from FastAPI backend with resilient offline fallback
class FestivalApiService {
  final String baseUrl;
  final http.Client _client;

  FestivalApiService({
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

  /// Get grouped festival calendar
  Future<({List<FestivalMonthGroup> groups, List<FestivalItem> allFestivals})>
      getFestivals({
    String tradition = 'all',
    int year = 2026,
    String? search,
  }) async {
    final queryParams = {
      'tradition': tradition,
      'year': year.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final uri = Uri.parse('$baseUrl/festivals').replace(queryParameters: queryParams);

    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final rawGroups = data['grouped_by_month'] as List<dynamic>? ?? [];
        final rawAll = data['all_festivals'] as List<dynamic>? ?? [];

        return (
          groups: rawGroups.map((e) => FestivalMonthGroup.fromJson(e as Map<String, dynamic>)).toList(),
          allFestivals: rawAll.map((e) => FestivalItem.fromJson(e as Map<String, dynamic>)).toList(),
        );
      }
    } catch (e) {
      debugPrint('Festival API call failed ($e). Using offline master dataset.');
    }

    return _generateOfflineFestivals(tradition: tradition, year: year, search: search);
  }

  ({List<FestivalMonthGroup> groups, List<FestivalItem> allFestivals})
      _generateOfflineFestivals({
    String tradition = 'all',
    int year = 2026,
    String? search,
  }) {
    final monthsGuj = [
      'જાન્યુઆરી', 'ફેબ્રુઆરી', 'માર્ચ', 'એપ્રિલ', 'મે', 'જૂન',
      'જુલાઈ', 'ઓગસ્ટ', 'સપ્ટેમ્બર', 'ઓક્ટોબર', 'નવેમ્બર', 'ડિસેમ્બર'
    ];
    final monthsEng = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    final master = [
      const FestivalItem(
        id: 'f-1',
        nameGujarati: 'મકરસંક્રાંતિ (ઉત્તરાયણ)',
        nameEnglish: 'Makar Sankranti',
        date: '2026-01-14',
        dateFormatted: '14 જાન્યુઆરી 2026, બુધવાર',
        dayNumber: 14, monthNumber: 1, year: 2026,
        gujaratiMonth: 'પોષ', paksha: 'વદ', tithi: 'અગિયારસ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'સૂર્યનું મકર રાશિમાં પ્રવેશ, પતંગોત્સવ, દાન-પુણ્ય અને તલ-ગોળનો મહિમા.',
        description: 'ગુજરાતનો સૌથી મોટો પતંગોત્સવ. આ દિવસે સૂર્ય દક્ષિણાયનમાંથી ઉત્તરાયણ થાય છે.',
        rituals: ['પતંગોત્સવ', 'ગાયોને ઘાસ', 'તલ-ગોળ દાન', 'ખિચડો'],
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-2',
        nameGujarati: 'પ્રજાસત્તાક દિન (Republic Day)',
        nameEnglish: 'Republic Day',
        date: '2026-01-26',
        dateFormatted: '26 જાન્યુઆરી 2026, સોમવાર',
        dayNumber: 26, monthNumber: 1, year: 2026,
        gujaratiMonth: 'મહા', paksha: 'સુદ', tithi: 'આઠમ',
        tradition: 'bank_holiday', traditionGujarati: 'રાષ્ટ્રીય પર્વ',
        significance: 'ભારતીય બંધારણ અમલમાં આવવાનો ગૌરવ દિવસ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-3',
        nameGujarati: 'મહા શિવરાત્રી',
        nameEnglish: 'Maha Shivratri',
        date: '2026-02-15',
        dateFormatted: '15 ફેબ્રુઆરી 2026, રવિવાર',
        dayNumber: 15, monthNumber: 2, year: 2026,
        gujaratiMonth: 'મહા', paksha: 'વદ', tithi: 'તેરસ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'ભગવાન શિવ અને માતા પાર્વતીના વિવાહનો મહાપર્વ, ચાર પ્રહરની પૂજા.',
        rituals: ['બિલ્વપત્ર પૂજન', 'દૂધ અભિષેક', 'રાત્રિ જાગરણ'],
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-4',
        nameGujarati: 'ધૂળેટી (રંગોત્સવ)',
        nameEnglish: 'Dhuleti (Holi)',
        date: '2026-03-04',
        dateFormatted: '04 માર્ચ 2026, બુધવાર',
        dayNumber: 4, monthNumber: 3, year: 2026,
        gujaratiMonth: 'ફાગણ', paksha: 'વદ', tithi: 'એકમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'આનંદ, પ્રેમ અને રંગોથી ઉલ્લાસપૂર્વક ઉજવાતો ઉત્સવ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-5',
        nameGujarati: 'મહાવીર જયંતી (જૈન પર્વ)',
        nameEnglish: 'Mahavir Jayanti',
        date: '2026-03-31',
        dateFormatted: '31 માર્ચ 2026, મંગળવાર',
        dayNumber: 31, monthNumber: 3, year: 2026,
        gujaratiMonth: 'ચૈત્ર', paksha: 'સુદ', tithi: 'તેરસ',
        tradition: 'jain', traditionGujarati: 'જૈન પર્વ',
        significance: 'જૈન ધર્મના ૨૪મા તીર્થંકર ભગવાન મહાવીર સ્વામીનો જન્મ કલ્યાણક.',
        rituals: ['જિનાલય પ્રક્ષાલ', 'રથયાત્રા', 'જીવદયા દાન'],
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-6',
        nameGujarati: 'રામ નવમી',
        nameEnglish: 'Ram Navami',
        date: '2026-03-27',
        dateFormatted: '27 માર્ચ 2026, શુક્રવાર',
        dayNumber: 27, monthNumber: 3, year: 2026,
        gujaratiMonth: 'ચૈત્ર', paksha: 'સુદ', tithi: 'નોમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'મર્યાદા પુરુષોત્તમ ભગવાન શ્રી રામનો જન્મોત્સવ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-7',
        nameGujarati: 'જગન્નાથ રથયાત્રા (અષાઢી બીજ)',
        nameEnglish: 'Rath Yatra',
        date: '2026-06-16',
        dateFormatted: '16 જૂન 2026, મંગળવાર',
        dayNumber: 16, monthNumber: 6, year: 2026,
        gujaratiMonth: 'અષાઢ', paksha: 'સુદ', tithi: 'બીજ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'અમદાવાદમાં ભગવાન જગન્નાથજીની ભવ્ય રથયાત્રા, કચ્છનું નવું વર્ષ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-8',
        nameGujarati: 'જન્માષ્ટમી (કૃષ્ણ જન્મોત્સવ)',
        nameEnglish: 'Janmashtami',
        date: '2026-09-04',
        dateFormatted: '04 સપ્ટેમ્બર 2026, શુક્રવાર',
        dayNumber: 4, monthNumber: 9, year: 2026,
        gujaratiMonth: 'શ્રાવણ', paksha: 'વદ', tithi: 'આઠમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'ભગવાન શ્રીકૃષ્ણનો જન્મોત્સવ, દ્વારકા-ડાકોરમાં મહાઉત્સવ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-9',
        nameGujarati: 'સંવત્સરી (મિચ્છામિ દુક્કડમ્)',
        nameEnglish: 'Samvatsari',
        date: '2026-09-15',
        dateFormatted: '15 સપ્ટેમ્બર 2026, મંગળવાર',
        dayNumber: 15, monthNumber: 9, year: 2026,
        gujaratiMonth: 'ભાદરવો', paksha: 'સુદ', tithi: 'ચોથ',
        tradition: 'jain', traditionGujarati: 'જૈન પર્વ',
        significance: 'જૈન ધર્મનો સર્વોચ્ચ ક્ષમાપના દિવસ - મિચ્છામિ દુક્કડમ્.',
        rituals: ['પ્રતિક્રમણ', 'ક્ષમાયાચના'],
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-10',
        nameGujarati: 'ગાંધી જયંતી',
        nameEnglish: 'Gandhi Jayanti',
        date: '2026-10-02',
        dateFormatted: '02 ઑક્ટોબર 2026, શુક્રવાર',
        dayNumber: 2, monthNumber: 10, year: 2026,
        gujaratiMonth: 'ભાદરવો', paksha: 'વદ', tithi: 'છઠ',
        tradition: 'bank_holiday', traditionGujarati: 'રાષ્ટ્રીય પર્વ',
        significance: 'રાષ્ટ્રપિતા મહાત્મા ગાંધીજીનો જન્મદિન (અહિંસા દિવસ).',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-11',
        nameGujarati: 'નવરાત્રી પ્રારંભ (પહેલું નોરતું)',
        nameEnglish: 'Navratri Begins',
        date: '2026-10-11',
        dateFormatted: '11 ઑક્ટોબર 2026, રવિવાર',
        dayNumber: 11, monthNumber: 10, year: 2026,
        gujaratiMonth: 'આસો', paksha: 'સુદ', tithi: 'એકમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'ગુજરાતનો વિશ્વપ્રસિદ્ધ નવરાત્રી ગરબા મહોત્સવ અને આદ્યશક્તિ પૂજન.',
        isMajor: true, isBankHoliday: false,
      ),
      const FestivalItem(
        id: 'f-12',
        nameGujarati: 'વિજયાદશમી (દશેરા)',
        nameEnglish: 'Dussehra',
        date: '2026-10-20',
        dateFormatted: '20 ઑક્ટોબર 2026, મંગળવાર',
        dayNumber: 20, monthNumber: 10, year: 2026,
        gujaratiMonth: 'આસો', paksha: 'સુદ', tithi: 'દશમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'અધર્મ પર ધર્મનો વિજય, શમી પૂજન અને ફાફડા-જલેબી ઉત્સવ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-13',
        nameGujarati: 'શરદ પૂર્ણિમા',
        nameEnglish: 'Sharad Purnima',
        date: '2026-10-26',
        dateFormatted: '26 ઑક્ટોબર 2026, સોમવાર',
        dayNumber: 26, monthNumber: 10, year: 2026,
        gujaratiMonth: 'આસો', paksha: 'સુદ', tithi: 'પૂનમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'ચંદ્ર સોળે કળાએ ખીલે છે, દૂધ-પૌંઆનો પ્રસાદ અને ડાકોરનો મેળો.',
        isMajor: true, isBankHoliday: false,
      ),
      const FestivalItem(
        id: 'f-14',
        nameGujarati: 'ધનતેરસ',
        nameEnglish: 'Dhanteras',
        date: '2026-11-07',
        dateFormatted: '07 નવેમ્બર 2026, શનિવાર',
        dayNumber: 7, monthNumber: 11, year: 2026,
        gujaratiMonth: 'આસો', paksha: 'વદ', tithi: 'તેરસ',
        tradition: 'hindu', traditionGujarati: 'દિવાળી પર્વ',
        significance: 'લક્ષ્મીજી અને ધન્વંતરિ ભગવાનનું પૂજન, સોના-ચાંદીની ખરીદી.',
        isMajor: true, isBankHoliday: false,
      ),
      const FestivalItem(
        id: 'f-15',
        nameGujarati: 'દિવાળી (લક્ષ્મી પૂજન)',
        nameEnglish: 'Diwali',
        date: '2026-11-09',
        dateFormatted: '09 નવેમ્બર 2026, સોમવાર',
        dayNumber: 9, monthNumber: 11, year: 2026,
        gujaratiMonth: 'આસો', paksha: 'વદ', tithi: 'અમાસ',
        tradition: 'hindu', traditionGujarati: 'દિવાળી પર્વ',
        significance: 'દીપોત્સવ મહાપર્વ, ચોપડા પૂજન અને લક્ષ્મી આરાધના.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-16',
        nameGujarati: 'બેસતું વર્ષ (નૂતન વર્ષ વિ.સં. ૨૦૮૩)',
        nameEnglish: 'New Year (Bestu Varas)',
        date: '2026-11-10',
        dateFormatted: '10 નવેમ્બર 2026, મંગળવાર',
        dayNumber: 10, monthNumber: 11, year: 2026,
        gujaratiMonth: 'કારતક', paksha: 'સુદ', tithi: 'એકમ',
        tradition: 'hindu', traditionGujarati: 'દિવાળી પર્વ',
        significance: 'ગુજરાતી નવું વર્ષ, સાલમુબારક અને મંદિરોમાં અન્નકૂટ ઉત્સવ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-17',
        nameGujarati: 'ભાઈબીજ',
        nameEnglish: 'Bhai Dooj',
        date: '2026-11-11',
        dateFormatted: '11 નવેમ્બર 2026, બુધવાર',
        dayNumber: 11, monthNumber: 11, year: 2026,
        gujaratiMonth: 'કારતક', paksha: 'સુદ', tithi: 'બીજ',
        tradition: 'hindu', traditionGujarati: 'દિવાળી પર્વ',
        significance: 'ભાઈ-બહેનના સ્નેહનું પર્વ.',
        isMajor: true, isBankHoliday: true,
      ),
      const FestivalItem(
        id: 'f-18',
        nameGujarati: 'લાભ પાંચમ',
        nameEnglish: 'Labh Pancham',
        date: '2026-11-14',
        dateFormatted: '14 નવેમ્બર 2026, શનિવાર',
        dayNumber: 14, monthNumber: 11, year: 2026,
        gujaratiMonth: 'કારતક', paksha: 'સુદ', tithi: 'પાંચમ',
        tradition: 'hindu', traditionGujarati: 'દિવાળી પર્વ',
        significance: 'નવા વેપાર-ધંધાના શુભારંભનો શ્રેષ્ઠ દિવસ.',
        isMajor: true, isBankHoliday: false,
      ),
      const FestivalItem(
        id: 'f-19',
        nameGujarati: 'દેવ દિવાળી',
        nameEnglish: 'Dev Diwali',
        date: '2026-11-24',
        dateFormatted: '24 નવેમ્બર 2026, મંગળવાર',
        dayNumber: 24, monthNumber: 11, year: 2026,
        gujaratiMonth: 'કારતક', paksha: 'સુદ', tithi: 'પૂનમ',
        tradition: 'hindu', traditionGujarati: 'હિન્દુ તહેવાર',
        significance: 'દેવતાઓનો દીપોત્સવ, ગિરનાર પરિક્રમા પૂર્ણ અને દીપદાન.',
        isMajor: true, isBankHoliday: false,
      ),
    ];

    var filtered = master.where((f) => f.year == year).toList();

    if (tradition != 'all' && tradition != 'both') {
      if (tradition == 'hindu') {
        filtered = filtered.where((f) => f.tradition == 'hindu' || f.tradition == 'vrat' || f.isBankHoliday).toList();
      } else if (tradition == 'jain') {
        filtered = filtered.where((f) => f.tradition == 'jain' || f.isBankHoliday).toList();
      } else if (tradition == 'bank_holiday') {
        filtered = filtered.where((f) => f.isBankHoliday).toList();
      } else if (tradition == 'vrat') {
        filtered = filtered.where((f) => f.tradition == 'vrat').toList();
      }
    }

    if (search != null && search.trim().isNotEmpty) {
      final q = search.trim().toLowerCase();
      filtered = filtered.where((f) =>
          f.nameGujarati.toLowerCase().contains(q) ||
          f.nameEnglish.toLowerCase().contains(q) ||
          f.significance.toLowerCase().contains(q)).toList();
    }

    final groups = <FestivalMonthGroup>[];
    for (int m = 1; m <= 12; m++) {
      final monthFests = filtered.where((f) => f.monthNumber == m).toList();
      if (monthFests.isNotEmpty) {
        groups.add(
          FestivalMonthGroup(
            monthNumber: m,
            monthNameGujarati: monthsGuj[m - 1],
            monthNameEnglish: monthsEng[m - 1],
            year: year,
            festivals: monthFests,
          ),
        );
      }
    }

    return (groups: groups, allFestivals: filtered);
  }
}
