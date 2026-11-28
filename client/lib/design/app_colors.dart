import 'package:flutter/material.dart';

/// The sole source of color values for the product.
/// Sacred Sunrise design system — warm sunrise gradients, organic cards, golden glow.
abstract final class AppColors {
  // ─── Primary Sunrise Gradient Colors ───
  /// Deep sunrise orange — primary brand accent, header gradient start
  static const Color sunriseOrange = Color(0xFFFF6B35);

  /// Warm saffron orange — gradient midpoint, secondary accent
  static const Color warmSaffron = Color(0xFFF7931E);

  /// Golden yellow — highlight, today marker, active states
  static const Color goldenYellow = Color(0xFFFFD93D);

  // ─── Surface & Background Colors ───
  /// App background — warm almost-white cream
  static const Color creamWhite = Color(0xFFFFFBF5);

  /// Soft warm tint for sections, current item highlight
  static const Color softCream = Color(0xFFFFF5E1);

  /// Card/surface white — pure white for card backgrounds
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  /// Soft peach border color for cards and dividers
  static const Color softPeach = Color(0xFFFFE4C4);

  // ─── Text Colors ───
  /// Primary body text — warm dark brown (not pure black)
  static const Color warmBrown = Color(0xFF3D2914);

  /// Muted text / labels — olive-brown
  static const Color mutedBrown = Color(0xFF8B7355);

  // ─── Semantic / Status Colors ───
  /// Auspicious / good — warm green
  static const Color auspiciousGreen = Color(0xFF4CAF50);

  /// Inauspicious / avoid — warm red
  static const Color cautionRed = Color(0xFFE53935);

  /// Festival marker dot color
  static const Color festivalPink = Color(0xFFFF7043);

  // ─── Dark Mode Colors ───
  /// Dark mode base background
  static const Color darkBase = Color(0xFF1A1210);

  /// Dark mode card surface
  static const Color darkSurface = Color(0xFF2A1F18);

  /// Dark mode elevated surface
  static const Color darkElevated = Color(0xFF3D2E24);

  // ─── Legacy Compatibility (aliased for smooth migration) ───
  /// @deprecated Use sunriseOrange instead
  static const Color deepMaroon = sunriseOrange;

  /// @deprecated Use warmSaffron instead
  static const Color marigoldSaffron = warmSaffron;

  /// @deprecated Use mutedBrown instead
  static const Color antiqueGold = Color(0xFFC49A45);

  /// @deprecated Use darkBase instead
  static const Color indigoNight = darkBase;

  /// @deprecated Use warmBrown instead
  static const Color charcoalInk = warmBrown;

  /// @deprecated Use creamWhite instead
  static const Color parchmentIvory = creamWhite;

  /// @deprecated Use softCream instead
  static const Color currentHighlight = softCream;

  /// @deprecated Use softPeach instead
  static const Color borderLight = softPeach;

  // ─── Gradient Definitions ───
  /// Main sunrise header gradient (top → bottom)
  static const LinearGradient sunriseGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFF6B35),
      Color(0xFFF7931E),
      Color(0xFFFFD93D),
      Color(0xFFFFF5E1),
    ],
    stops: [0.0, 0.3, 0.6, 1.0],
  );

  /// Horizontal sunrise gradient (for chips, pills, buttons)
  static const LinearGradient sunriseGradientH = LinearGradient(
    colors: [
      Color(0xFFFF6B35),
      Color(0xFFF7931E),
    ],
  );

  /// Card warm shadow color
  static Color cardShadow = const Color(0xFFFF6B35).withValues(alpha: 0.08);

  /// Card warm shadow (stronger for elevated elements)
  static Color elevatedShadow = const Color(0xFFFF6B35).withValues(alpha: 0.15);
}
