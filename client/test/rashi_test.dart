import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/rashi/rashi_screen.dart';

void main() {
  testWidgets('RashiScreen renders 12 zodiac selector, segmented control, and lucky chips', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const RashiScreen(),
      ),
    );

    // Initial pump and settle
    await tester.pumpAndSettle();

    // Verify AppBar Title
    expect(find.text('રાશિ ભવિષ્ય (Horoscope)'), findsOneWidget);

    // Verify Zodiac items in horizontal selector
    expect(find.text('મેષ'), findsWidgets);
    expect(find.text('વૃષભ'), findsWidgets);

    // Verify Period Segmented Control (Today, Weekly, Monthly)
    expect(find.text('આજનું'), findsOneWidget);
    expect(find.text('સાપ્તાહિક'), findsOneWidget);
    expect(find.text('માસિક'), findsOneWidget);

    // Verify Lucky Elements Section
    expect(find.text('શુભ પરિમાણો (Lucky Elements)'), findsOneWidget);
    expect(find.textContaining('શુભ રંગ:'), findsOneWidget);
    expect(find.textContaining('શુભ અંક:'), findsOneWidget);

    // Verify Aspects Section
    expect(find.text('વિસ્તૃત ફળાદેશ (Aspects)'), findsOneWidget);
    expect(find.text('સામાન્ય'), findsOneWidget);
  });
}
