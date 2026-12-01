import 'package:flutter/material.dart';

/// Campus — the university visual language of Presente.
///
/// Material 3 stays as *behavior*; the skin is fully replaced: warm paper,
/// navy ink, burgundy for actions, brass for identity. Hierarchy comes from
/// typography and whitespace, never from shadows or gradients: surfaces are
/// separated by thin 1px rules. The single allowed shadow lives on the bottom
/// action bar. Every value here is a token: no widget hardcodes a color.
abstract final class Campus {
  // Paper & surfaces
  static const paper = Color(0xFFFAF7F2);
  static const cream = Color(0xFFFAF7F2);
  static const surface = Color(0xFFFFFFFF);
  static const rule = Color(0xFFE4DED3);

  // Ink & navy surfaces: the navy is not only ink, it carries whole blocks
  // (the masthead) the way the burgundy carries the CTA.
  static const ink = Color(0xFF12233B);
  static const navy = Color(0xFF12233B);
  static const navyDeep = Color(0xFF0E1B2E);
  static const inkSoft = Color(0xFF5A6B80);

  // Identity
  static const burgundy = Color(0xFF7A1F2B);
  static const brass = Color(0xFFC8A24A);
  static const success = Color(0xFF1F7A4D);
  static const warning = Color(0xFFB7791F);
  static const danger = Color(0xFF9B2C2C);

  // Shape: 12 cards, 10 rows, 999 pills
  static const radiusCard = 12.0;
  static const radiusRow = 10.0;
  static const radiusPill = 999.0;
  static const radiusSheet = 24.0;

  // Type families (bundled as assets: the classroom demo has no wifi)
  static const serif = 'PlayfairDisplay';
  static const sans = 'Inter';

  // Spacing scale
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  // Motion budget: 180ms state, 400ms ring, 600ms seal
  static const state = Duration(milliseconds: 180);
  static const ring = Duration(milliseconds: 400);
  static const seal = Duration(milliseconds: 600);
}

/// Serif display type: Playfair Display 700 with tight tracking, for headings
/// and institutional captions.
TextStyle displayStyle({
  double size = 20,
  Color color = Campus.ink,
  FontStyle? fontStyle,
  double? height,
}) {
  return TextStyle(
    fontFamily: Campus.serif,
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
    fontStyle: fontStyle,
    height: height,
    letterSpacing: -0.5,
  );
}

/// Data type: Inter with tabular figures, so counters and totals never jitter
/// while they change.
TextStyle dataStyle({double size = 15, Color color = Campus.ink}) {
  return TextStyle(
    fontFamily: Campus.sans,
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: color,
    letterSpacing: -0.2,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Small-caps section label. Callers pass already-uppercased copy; the wide
/// tracking does the institutional work.
TextStyle label({Color color = Campus.inkSoft}) {
  return TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 2.2,
    color: color,
  );
}

ThemeData campusTheme() {
  const scheme = ColorScheme.light(
    primary: Campus.burgundy,
    onPrimary: Campus.surface,
    secondary: Campus.brass,
    onSecondary: Campus.ink,
    surface: Campus.surface,
    onSurface: Campus.ink,
    error: Campus.danger,
    onError: Campus.surface,
    outline: Campus.rule,
  );

  final base = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: Campus.paper,
    textTheme: base.textTheme.apply(
      fontFamily: Campus.sans,
      bodyColor: Campus.ink,
      displayColor: Campus.ink,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Campus.surface,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
