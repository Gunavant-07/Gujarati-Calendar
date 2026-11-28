import 'package:flutter/material.dart';
import 'design/app_theme.dart';
import 'screens/app_shell.dart';

/// Global notifier for live theme switching between light and dark mode.
/// Defaults to ThemeMode.light so the user gets the vibrant Sacred Sunrise white theme!
final ValueNotifier<ThemeMode> appThemeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.light);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GujaratiPanchangApp());
}

class GujaratiPanchangApp extends StatelessWidget {
  const GujaratiPanchangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeModeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'ગુજરાતી પંચાંગ',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          home: const AppShell(),
        );
      },
    );
  }
}
