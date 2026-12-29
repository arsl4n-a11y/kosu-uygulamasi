import 'package:flutter/material.dart';

const navy = Color(0xFF070B1F);
const navyCard = Color(0xFF121A3A);

enum AppPalette {
  emerald(Color(0xFF2CF5C8)),
  neon(Color(0xFFFF4FD8)),
  cobalt(Color(0xFF52C7FF)),
  gold(Color(0xFFFFD45C)); // supporters only

  const AppPalette(this.primary);
  final Color primary;
}

ThemeData buildTheme(AppPalette p, {bool sun = false}) {
  final scheme = sun
      ? const ColorScheme.light(primary: Colors.black, surface: Colors.white)
      : ColorScheme.dark(primary: p.primary, onPrimary: navy, surface: navy);
  return ThemeData(useMaterial3: true, colorScheme: scheme);
}

/// Route line colour by speed (km/h), used by the map module.
Color paceColor(double kmh) {
  if (kmh < 6) return const Color(0xFF2979FF);
  if (kmh < 11) return const Color(0xFF00C853);
  if (kmh < 15) return const Color(0xFFAA00FF);
  return const Color(0xFFE5004C);
}
