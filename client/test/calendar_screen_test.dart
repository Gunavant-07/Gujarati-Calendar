import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/calendar/calendar_screen.dart';
import 'package:gujaratipanchang/screens/calendar/widgets/calendar_grid.dart';
import 'package:gujaratipanchang/screens/calendar/widgets/calendar_header.dart';
import 'package:gujaratipanchang/screens/calendar/widgets/diary_page_flip.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: child,
    );
  }

  testWidgets('CalendarScreen renders header, weekdays, grid, and legend', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        CalendarScreen(initialDate: DateTime(2026, 9, 1)),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Check App Bar & Header
    expect(find.text('માસિક પંચાંગ (Calendar)'), findsOneWidget);
    expect(find.byType(CalendarHeader), findsOneWidget);
    expect(find.text('સપ્ટેમ્બર 2026'), findsOneWidget);
    expect(find.textContaining('વિ. સં.'), findsOneWidget);

    // 2. Check Weekdays
    expect(find.text('રવિ'), findsOneWidget);
    expect(find.text('સોમ'), findsOneWidget);
    expect(find.text('શનિ'), findsOneWidget);

    // 3. Check Calendar Grid & Diary Flip
    expect(find.byType(DiaryPageFlip), findsOneWidget);
    expect(find.byType(CalendarGrid), findsOneWidget);

    // 4. Check Legend
    expect(find.textContaining('આજનો દિવસ'), findsOneWidget);
    expect(find.textContaining('તહેવાર'), findsOneWidget);
    expect(find.textContaining('વ્રત'), findsOneWidget);
  });

  testWidgets('Calendar navigation chevrons change month and reveal Jump to Today', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        CalendarScreen(initialDate: DateTime.now()),
      ),
    );
    await tester.pumpAndSettle();

    // In current month, "Jump to today" is not visible
    expect(find.textContaining('Jump to today'), findsNothing);

    // Tap next month chevron
    final nextButton = find.byTooltip('Next Month (Swipe Up / Page Down)');
    expect(nextButton, findsOneWidget);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    // Now in future month, "Jump to today" should be visible
    expect(find.textContaining('Jump to today'), findsOneWidget);

    // Tap "Jump to today"
    await tester.tap(find.textContaining('Jump to today'));
    await tester.pumpAndSettle();

    // Returned to current month
    expect(find.textContaining('Jump to today'), findsNothing);
  });

  testWidgets('Tapping a date cell opens the quick detail bottom sheet', (tester) async {
    await tester.pumpWidget(
      buildTestableWidget(
        CalendarScreen(initialDate: DateTime(2026, 9, 1)),
      ),
    );
    await tester.pumpAndSettle();

    // Tap day 15 cell
    final dayCell = find.text('15');
    expect(dayCell, findsWidgets);
    await tester.tap(dayCell.first);
    await tester.pumpAndSettle();

    // Bottom sheet with date details is shown
    expect(find.textContaining('15 સપ્ટેમ્બર 2026'), findsOneWidget);
    expect(find.textContaining('આ દિવસ માટે રીમાઇન્ડર સેટ કરો'), findsOneWidget);
  });
}
