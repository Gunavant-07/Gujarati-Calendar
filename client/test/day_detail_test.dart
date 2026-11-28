import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/models/panchang_models.dart';
import 'package:gujaratipanchang/screens/day_detail/day_detail_sheet.dart';
import 'package:gujaratipanchang/screens/day_detail/widgets/choghadiya_timeline_strip.dart';
import 'package:gujaratipanchang/screens/day_detail/widgets/panchang_data_table.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('DayDetailSheet renders header, Choghadiya strips, Panchang table, and reminder button', (tester) async {
    final mockData = PanchangDayData.mockToday();

    await tester.pumpWidget(
      buildTestableWidget(
        DayDetailSheet(data: mockData),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Header checks
    expect(find.text(mockData.gregorianFormatted), findsOneWidget);
    expect(find.textContaining('વિ. સં.'), findsOneWidget);

    // 2. Choghadiya Timeline Strips
    expect(find.byType(ChoghadiyaTimelineStrip), findsOneWidget);
    expect(find.textContaining('ચોઘડિયા સમયરેખા'), findsOneWidget);
    expect(find.textContaining('દિવસના ચોઘડિયા'), findsOneWidget);
    expect(find.textContaining('રાત્રિના ચોઘડિયા'), findsOneWidget);

    // 3. Panchang Table checks
    expect(find.byType(PanchangDataTable), findsOneWidget);
    expect(find.textContaining('પંચાંગ અંગ'), findsOneWidget);
    expect(find.textContaining('સૂર્ય અને ચંદ્ર સમય'), findsOneWidget);
    expect(find.textContaining('શુભ અને અશુભ મુહૂર્ત'), findsOneWidget);

    // 4. Primary Reminder Action Button
    expect(find.textContaining('આ દિવસ માટે રીમાઇન્ડર સેટ કરો'), findsOneWidget);
  });

  testWidgets('ChoghadiyaTimelineStrip reveals inspection pill when slot tapped', (tester) async {
    final mockData = PanchangDayData.mockToday();

    await tester.pumpWidget(
      buildTestableWidget(
        DayDetailSheet(data: mockData),
      ),
    );
    await tester.pumpAndSettle();

    // Tap on a Choghadiya slot named 'લાભ'
    final labhSlot = find.text('લાભ').first;
    await tester.tap(labhSlot);
    await tester.pumpAndSettle();

    // Inspection pill should appear with full info
    expect(find.textContaining('Labh'), findsWidgets);
  });
}
