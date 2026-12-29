import 'package:flutter/material.dart';

enum AppPalette {
  emerald(Color(0xFF00896F), Color(0xFF12C2C9), Brightness.light),
  neon(Color(0xFF8B2CF5), Color(0xFFFF3DAE), Brightness.dark),
  cobalt(Color(0xFF1746C9), Color(0xFF8FD8FF), Brightness.light),
  gold(Color(0xFF8A6500), Color(0xFFFFD45C), Brightness.dark); // supporters only

  const AppPalette(this.primary, this.accent, this.brightness);
  final Color primary, accent;
  final Brightness brightness;
}

ThemeData buildTheme(AppPalette p, {bool sun = false}) {
  var scheme = ColorScheme.fromSeed(
    seedColor: p.primary,
    brightness: sun ? Brightness.light : p.brightness,
  ).copyWith(secondary: p.accent);
  if (sun) {
    scheme = scheme.copyWith(
      surface: Colors.white, onSurface: Colors.black,
      primary: Colors.black, onPrimary: Colors.white,
    );
  }
  return ThemeData(useMaterial3: true, colorScheme: scheme);
}

/// Route line colour by speed (km/h), used by the map module.
Color paceColor(double kmh) {
  if (kmh < 6) return const Color(0xFF2979FF);
  if (kmh < 11) return const Color(0xFF00C853);
  if (kmh < 15) return const Color(0xFFAA00FF);
  return const Color(0xFFE5004C);
}
