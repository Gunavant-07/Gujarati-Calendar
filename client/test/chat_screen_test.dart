import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gujaratipanchang/design/app_theme.dart';
import 'package:gujaratipanchang/screens/chatbot/chat_screen.dart';

void main() {
  testWidgets('ChatScreen renders title, welcome message, suggestion chips, and input bar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const ChatScreen(),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Title in AppBar
    expect(find.text('પંચાંગ સહાયક (AI Assistant)'), findsOneWidget);

    // Verify Welcome message from bot
    expect(find.textContaining('ગુજરાતી પંચાંગ સહાયક'), findsOneWidget);

    // Verify Suggested query chips
    expect(find.text('આજની તિથિ?'), findsOneWidget);
    expect(find.text('આજના ચોઘડિયા?'), findsOneWidget);

    // Verify Input bar and Send icon
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(find.byIcon(Icons.mic_none_outlined), findsOneWidget);
  });

  testWidgets('ChatScreen sends query when suggested chip is tapped and shows response with source badge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const ChatScreen(),
      ),
    );

    await tester.pumpAndSettle();

    // Tap on 'આજની તિથિ?' chip
    await tester.tap(find.text('આજની તિથિ?'));
    await tester.pumpAndSettle();

    // Verify user bubble appears
    expect(find.text('આજની તિથિ?'), findsWidgets);

    // Verify bot response with source caption appears
    expect(find.textContaining('સંદર્ભ: આજનું પંચાંગ'), findsOneWidget);
  });
}
