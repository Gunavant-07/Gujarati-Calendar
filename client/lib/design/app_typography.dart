import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Named type tokens for the Sacred Sunrise design system.
/// Uses Hind Vadodara for Gujarati + Poppins for Latin — warm & rounded feel.
abstract final class AppTypography {
  static const String displayFontFamily = 'Poppins';
  static const String bodyFontFamily = 'Poppins';
  static const String gujaratiFontFamily = 'Noto Sans Gujarati';

  static const List<String> _displayFallback = <String>[
    gujaratiFontFamily,
    'sans-serif',
  ];
  static const List<String> _bodyFallback = <String>[
    gujaratiFontFamily,
    'sans-serif',
  ];

  static const TextStyle display28 = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: _displayFallback,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );
  static const TextStyle display22 = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: _displayFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );
  static const TextStyle display18 = TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: _displayFallback,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static const TextStyle body16 = TextStyle(
    fontFamily: bodyFontFamily,
    fontFamilyFallback: _bodyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static const TextStyle body14 = TextStyle(
    fontFamily: bodyFontFamily,
    fontFamilyFallback: _bodyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  static const TextStyle body12 = TextStyle(
    fontFamily: bodyFontFamily,
    fontFamilyFallback: _bodyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
}
