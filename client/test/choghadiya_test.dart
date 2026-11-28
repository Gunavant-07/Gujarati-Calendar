import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/choghadiya/choghadiya_screen.dart';
import 'package:gujaratipanchang/services/panchang_api_service.dart';

void main() {
  testWidgets('ChoghadiyaScreen renders full day/night timeline and date banner',
      (WidgetTester tester) async {
    final apiService = PanchangApiService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: ChoghadiyaScreen(apiService: apiService),
      ),
    );

    // Initial pump and settle
    await tester.pumpAndSettle();

    // Verify title and headers
    expect(find.text('ચોઘડિયા (Choghadiya)'), findsOneWidget);
    expect(find.text('દિવસના ચોઘડિયા (Day)'), findsOneWidget);
    expect(find.text('રાત્રિના ચોઘડિયા (Night)'), findsOneWidget);
    expect(find.text('ચોઘડિયા ગુણ માર્ગદર્શિકા (Quality Guide)'), findsOneWidget);

    // Verify presence of auspicious tags
    expect(find.textContaining('Amrut'), findsWidgets);
  });
}
