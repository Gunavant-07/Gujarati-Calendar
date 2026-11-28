import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/settings/settings_screen.dart';

void main() {
  testWidgets('SettingsScreen renders grouped sections, switches, and about attribution', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Verify AppBar Title
    expect(find.text('સેટિંગ્સ (Settings)'), findsOneWidget);

    // 2. Verify Top Section Headers
    expect(find.text('સામાન્ય સેટિંગ્સ (General)'), findsOneWidget);
    expect(find.text('સૂચનાઓ (Notifications)'), findsOneWidget);

    // 3. Verify Key Settings tiles
    expect(find.text('ભાષા (Language)'), findsOneWidget);
    expect(find.text('પંચાંગ પદ્ધતિ (Calendar System)'), findsOneWidget);
    expect(find.text('મુખ્ય શહેર (Default Location)'), findsOneWidget);

    // 4. Verify Notification switches
    expect(find.text('દૈનિક સવારનું પંચાંગ (Morning Alert)'), findsOneWidget);
    expect(find.text('ચોઘડિયા પરિવર્તન એલર્ટ (Choghadiya Alerts)'), findsOneWidget);

    // 5. Scroll down to reveal Appearance and About sections
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('દેખાવ (Appearance & Motion)'), findsOneWidget);
    expect(find.text('એપ વિશે (About)'), findsOneWidget);
    expect(find.text('ડેટા સ્ત્રોત અને ગણતરી (Attribution)'), findsOneWidget);
    expect(find.textContaining('Swiss Ephemeris'), findsOneWidget);
  });
}
