import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/home/home_screen.dart';
import 'package:gujaratipanchang/screens/home/widgets/panchang_summary_card.dart';
import 'package:gujaratipanchang/screens/home/widgets/quick_actions_row.dart';
import 'package:gujaratipanchang/screens/home/widgets/upcoming_festivals_strip.dart';

void main() {
  testWidgets('HomeScreen renders header, summary card, quick actions, and FAB', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const HomeScreen(),
      ),
    );

    // Verify Title in AppBar
    expect(find.text('ગુજરાતી પંચાંગ'), findsOneWidget);

    // Verify PanchangSummaryCard exists
    expect(find.byType(PanchangSummaryCard), findsOneWidget);

    // Verify QuickActionsRow exists
    expect(find.byType(QuickActionsRow), findsOneWidget);

    // Verify UpcomingFestivalsStrip exists
    expect(find.byType(UpcomingFestivalsStrip), findsOneWidget);

    // Verify FAB "+ રીમાઇન્ડર (Reminder)"
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('+ રીમાઇન્ડર (Reminder)'), findsOneWidget);

    // Verify core Gujarati Panchang data in summary card
    expect(find.textContaining('વિ. સં.'), findsAtLeast(1));
    expect(find.textContaining('નક્ષત્ર'), findsOneWidget);
    expect(find.textContaining('યોગ'), findsOneWidget);
    expect(find.textContaining('સૂર્યોદય'), findsOneWidget);
    expect(find.textContaining('સૂર્યાસ્ત'), findsOneWidget);
  });
}
