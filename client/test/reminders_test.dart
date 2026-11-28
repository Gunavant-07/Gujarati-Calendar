import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/reminders/reminders_screen.dart';
import 'package:gujaratipanchang/services/reminder_api_service.dart';

void main() {
  testWidgets('RemindersScreen renders grouped sections and reminder badges',
      (WidgetTester tester) async {
    final apiService = ReminderApiService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: RemindersScreen(apiService: apiService),
      ),
    );

    // Initial pump and settle
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('મારા રીમાઇન્ડર્સ (My Reminders)'), findsOneWidget);

    // Verify presence of seeded reminders (Shraddh, Ekadashi, Birthday)
    expect(find.textContaining('શ્રાદ્ધ'), findsWidgets);
    expect(find.textContaining('એકાદશી'), findsWidgets);

    // Verify presence of recurrence badges (Tithi and Date)
    expect(find.textContaining('તિથિ'), findsWidgets);
    expect(find.textContaining('તારીખ'), findsWidgets);

    // Verify Add Reminder FAB
    expect(find.text('+ રીમાઇન્ડર (Add Reminder)'), findsOneWidget);
  });
}
