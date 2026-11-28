import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/muhurat/muhurat_screen.dart';
import 'package:gujaratipanchang/services/panchang_api_service.dart';

void main() {
  testWidgets('MuhuratScreen renders filter chips, range selector and result cards',
      (WidgetTester tester) async {
    final apiService = PanchangApiService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MuhuratScreen(apiService: apiService),
      ),
    );

    // Settle async loading
    await tester.pumpAndSettle();

    // Verify title
    expect(find.text('શુભ મુહૂર્ત (Muhurat)'), findsOneWidget);

    // Verify categories
    expect(find.textContaining('લગ્ન'), findsWidgets);
    expect(find.textContaining('ગૃહ પ્રવેશ'), findsWidgets);
    expect(find.textContaining('વાહન'), findsWidgets);

    // Verify range selector
    expect(find.textContaining('30 દિવસ'), findsWidgets);
    expect(find.textContaining('60 દિવસ'), findsWidgets);
    expect(find.textContaining('90 દિવસ'), findsWidgets);

    // Verify presence of auspicious time windows or results
    expect(find.textContaining('શુભ સમય:'), findsWidgets);
  });
}
