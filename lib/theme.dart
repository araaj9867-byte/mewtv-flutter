import 'package:flutter/material.dart';

class MewColors {
  static const bg = Color(0xFF000000);
  static const surface = Color(0xFF0C0C0E);
  static const card = Color(0xFF18181B);
  static const cardHigh = Color(0xFF232327);
  static const border = Color(0x1AFFFFFF);
  static const borderStrong = Color(0x47FFFFFF);
  static const text = Color(0xFFFFFFFF);
  static const textDim = Color(0xB8FFFFFF);
  static const muted = Color(0xFF9CA3AF);
  static const faint = Color(0x59FFFFFF);
}

ThemeData buildMewTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: MewColors.bg,
    colorScheme: const ColorScheme.dark(
      surface: MewColors.surface,
      primary: MewColors.text,
      onPrimary: Colors.black,
    ),
    useMaterial3: true,
    splashFactory: InkSparkle.splashFactory,
  );
}
