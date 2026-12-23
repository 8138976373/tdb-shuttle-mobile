import 'package:flutter/material.dart';

abstract final class DesignTokens {
  // Spacing grid (4pt / 8pt scale)
  static const double space2xs = 2;
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;
  static const double space2xl = 32;

  // Corner radii
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  // Accessibility tap target minimum (48dp)
  static const double minTapTarget = 48;

  // Motion (<250ms per design rules)
  static const Duration animFast = Duration(milliseconds: 160);
  static const Duration animNormal = Duration(milliseconds: 220);

  // Brand palette accents
  static const Color navyPrimary = Color(0xFF0E1A3D);
  static const Color navyDark = Color(0xFF161B33);
  static const Color goldRich = Color(0xFFD89B28);
  static const Color goldLight = Color(0xFFF2B24A);
}
