import 'package:flutter/material.dart';

const navy = Color(0xFF0F172A);
const navyCard = Color(0xFF1E293B);

enum AppPalette {
  emerald(Color(0xFF00F5D4)),
  neon(Color(0xFF8B5CF6)),
  cobalt(Color(0xFF52C7FF)),
  gold(Color(0xFFFFD45C)),
  coral(Color(0xFFFF8A8A)),
  green(Color(0xFF34D399)),
  rose(Color(0xFFFF6FB5)),
  flame(Color(0xFFFF4D4D));

  const AppPalette(this.primary);
  final Color primary;
}

ThemeData buildTheme(AppPalette p, {bool sun = false, int style = 0}) {
  if (!sun && style == 1) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(primary: Color.lerp(p.primary, Colors.black, 0.4)!, surface: const Color(0xFFFFF8EE)),
    );
  }
  final scheme = sun
      ? const ColorScheme.light(primary: Colors.black, surface: Colors.white)
      : ColorScheme.dark(primary: p.primary, onPrimary: navy, surface: navy);
  return ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: style == 2 ? 'monospace' : null);
}

/// Makes nav pill, tonal buttons and the like follow the accent colour.
ThemeData syncAccent(ThemeData t) {
  final c = t.colorScheme;
  return t.copyWith(
    colorScheme: c.copyWith(
      secondary: c.primary,
      secondaryContainer: c.primary.withOpacity(0.28),
      onSecondaryContainer: c.onSurface,
    ),
  );
}

/// Route line colour by speed (km/h), used by the map module.
Color paceColor(double kmh) {
  if (kmh < 6) return const Color(0xFF2979FF);
  if (kmh < 11) return const Color(0xFF00C853);
  if (kmh < 15) return const Color(0xFFAA00FF);
  return const Color(0xFFE5004C);
}
