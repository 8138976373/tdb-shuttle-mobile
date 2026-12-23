import 'package:flutter/material.dart';

abstract final class DesignTokens {
  static const double space2xs = 2;
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;
  static const double space2xl = 32;

  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  static const double minTapTarget = 48;

  static const Duration animFast = Duration(milliseconds: 160);
  static const Duration animNormal = Duration(milliseconds: 220);

  // Travel UI coral-rose & airy sky palette (matching reference UI)
  static const Color coralPrimary = Color(0xFFFF385C);
  static const Color coralDeep = Color(0xFFE11D48);
  static const Color blushSoft = Color(0xFFFFE6EB);
  static const Color blushBorder = Color(0xFFFDA4AF);
  static const Color badgeMaroon = Color(0xFF88293A);

  // Compatibility aliases for shared core cards
  static const Color navyPrimary = coralPrimary;
  static const Color navyDark = Color(0xFF1A1D26);
  static const Color goldRich = coralDeep;
  static const Color goldLight = Color(0xFFFF6B86);

  static const LinearGradient pageBackgroundLight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFFDCEBFA),
      Color(0xFFF7EBF1),
      Color(0xFFE6F0FC),
    ],
  );

  static const LinearGradient pageBackgroundDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFF111524),
      Color(0xFF1B1524),
      Color(0xFF101827),
    ],
  );
}
