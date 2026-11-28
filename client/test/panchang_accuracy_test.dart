import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/models/calendar_models.dart';
import 'package:gujaratipanchang/models/panchang_models.dart';

void main() {
  group('Gujarati Panchang Astronomical Accuracy Tests (PanchangLive Reference)', () {
    test('October 2, 2026 matches exact ground truth (Bhadarvo Vad Chhath, Rohini, Gandhi Jayanti)', () {
      final oct2 = DateTime(2026, 10, 2);
      final panchang = PanchangDayData.mockForDate(oct2);

      expect(panchang.vikramSamvatYear, 2082);
      expect(panchang.gujaratiMonth, 'ભાદરવો');
      expect(panchang.paksha, 'વદ');
      expect(panchang.tithi, 'છઠ');
      expect(panchang.nakshatra, contains('રોહિણી'));
      expect(panchang.festivalName, 'ગાંધી જયંતી');
      expect(panchang.vratName, contains('શ્રાદ્ધ'));
    });

    test('October 2026 Calendar Month Data contains accurate tithis, Amas, and Punam', () {
      final monthData = CalendarMonthData.generateFor(2026, 10);

      expect(monthData.vikramSamvatYear, 2082);
      expect(monthData.monthNameGujarati, 'ઓક્ટોબર');

      // Oct 2 is Bhadarvo Vad Chhath
      final day2 = monthData.days.firstWhere((d) => d.isCurrentMonth && d.dayNumber == 2);
      expect(day2.gujaratiTithi, 'વદ છઠ');
      expect(day2.nakshatra, 'રોહિણી');
      expect(day2.isHoliday, true);

      // Oct 10 is Bhadarvo Amas (Amas moon marker)
      final day10 = monthData.days.firstWhere((d) => d.isCurrentMonth && d.dayNumber == 10);
      expect(day10.gujaratiTithi, 'વદ અમાસ');
      expect(day10.isAmas, true);

      // Oct 11 is Aaso Sud Ekam (Navratri begins)
      final day11 = monthData.days.firstWhere((d) => d.isCurrentMonth && d.dayNumber == 11);
      expect(day11.gujaratiTithi, 'સુદ એકમ');
      expect(day11.hasFestival, true);

      // Oct 26 is Aaso Sud Punam (Sharad Purnima, Punam moon marker)
      final day26 = monthData.days.firstWhere((d) => d.isCurrentMonth && d.dayNumber == 26);
      expect(day26.gujaratiTithi, 'સુદ પૂનમ');
      expect(day26.isPunam, true);
    });
  });
}
