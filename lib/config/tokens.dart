import 'package:flutter/material.dart';

/// 3D Waffle Cafe palette (mockup B).
abstract final class AppColors {
  static const Color wallInner = Color(0xFFFFF3E8);
  static const Color wallOuter = Color(0xFFF6D9C4);
  static const Color background = wallInner;
  static const Color blush = Color(0xFFF3D5C8);
  static const Color surface = Color(0xFFFFFBF6);
  static const Color plate = Color(0xFFFFF8F3);
  static const Color ink = Color(0xFF5B3426);
  static const Color muted = Color(0xFF8C6B58);
  static const Color faint = Color(0xFFB9A79A);
  static const Color line = Color(0xFFEAD2C3);
  static const Color board = Color(0xFFEDBE6E);
  static const Color waffle = Color(0xFFEDBE6E);
  static const Color waffleEdge = Color(0xFFC9853A);
  static const Color wafflePocket = Color(0xFFC9853A);
  static const Color onAccent = Color(0xFFFFF8F2);
  static const Color scrim = Color(0x99000000);
  static const Color transparent = Color(0x00000000);

  static const Color berry = Color(0xFFE0587A);
  static const Color gold = Color(0xFFE8A945);
  static const Color blue = Color(0xFF5AA6DE);
  static const Color green = Color(0xFF7FE0BE);
  static const Color yellow = Color(0xFFFFDA6B);
  static const Color danger = Color(0xFFE0587A);

  static const Color cilek = Color(0xFFFF8FB1);
  static const Color nane = Color(0xFF7FE0BE);
  static const Color limon = Color(0xFFFFDA6B);
}

abstract final class Palette {
  /// Logical path colors; frosting PNGs cycle cilek/nane/limon by index % 3.
  static const List<Color> colors = [
    AppColors.cilek,
    AppColors.nane,
    AppColors.limon,
    Color(0xFFF09455),
    Color(0xFFE86AAD),
    Color(0xFFA678D8),
    Color(0xFF5AA6DE),
  ];

  static Color of(int index) => colors[index % colors.length];
}

abstract final class AppDimens {
  static const double page = 20;
  static const double gap = 12;
  static const double gapL = 20;
  static const double radius = 18;
  static const double maxContent = 520;
  static const double wide = 700;
  static const double buttonHeight = 56;
}

abstract final class AppMotion {
  static const Duration pulse = Duration(milliseconds: 1400);
  static const Duration win = Duration(milliseconds: 520);
  static const Duration startup = Duration(seconds: 8);
}

abstract final class CafeFonts {
  static const String familyPaytone = 'PaytoneOne';
  static const String familyBaloo = 'Baloo2';
  static const String familyLuckiest = 'LuckiestGuy';

  static TextStyle paytone({
    double size = 22,
    Color color = AppColors.ink,
    double height = 1.1,
    List<Shadow>? shadows,
  }) =>
      TextStyle(
        fontFamily: familyPaytone,
        fontWeight: FontWeight.w400,
        fontSize: size,
        height: height,
        color: color,
        shadows: shadows,
      );

  static TextStyle baloo({
    double size = 16,
    FontWeight weight = FontWeight.w800,
    Color color = AppColors.ink,
    double height = 1.2,
  }) =>
      TextStyle(
        fontFamily: familyBaloo,
        fontWeight: weight,
        fontSize: size,
        height: height,
        color: color,
      );

  static TextStyle luckiest({
    double size = 28,
    Color color = Colors.white,
    double height = 1.0,
  }) =>
      TextStyle(
        fontFamily: familyLuckiest,
        fontWeight: FontWeight.w400,
        fontSize: size,
        height: height,
        color: color,
      );
}
