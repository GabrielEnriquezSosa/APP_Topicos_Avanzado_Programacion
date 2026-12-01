import 'package:flutter/material.dart';

/// Grafito — the shared visual language for both apps.
///
/// Material 3 is kept as *behavior* (navigation, states, accessibility); the
/// skin is fully replaced: an explicit ColorScheme (never `fromSeed`), custom
/// typography, and elevation expressed with 1px borders instead of diffuse
/// shadows. Every value here is a token: no widget hardcodes a color.
abstract final class Grafito {
  // Surfaces (dark-first: near-black, never pure #000)
  static const canvas = Color(0xFF0B0D10);
  static const surface = Color(0xFF12151A);
  static const raised = Color(0xFF171B21);
  static const border = Color(0xFF262C36);
  static const borderStrong = Color(0xFF333C48);

  // Text
  static const ink = Color(0xFFEDF1F5);
  static const inkMuted = Color(0xFF93A0AF);
  static const inkFaint = Color(0xFF5C6675);

  // One accent carries the action; the rest are semantic and never used alone
  static const accent = Color(0xFF5EEAD4);
  static const accentInk = Color(0xFF062B25);
  static const violet = Color(0xFFA78BFA);
  static const success = Color(0xFF34D399);
  static const danger = Color(0xFFF87171);
  static const warning = Color(0xFFFBBF24);
  static const onDeep = Color(0xFF1B1035);

  // Shape
  static const radiusKey = 14.0;
  static const radiusCard = 16.0;
  static const radiusSheet = 26.0;

  // Type families (bundled as assets: the classroom demo has no wifi)
  static const sans = 'Inter';
  static const mono = 'JetBrainsMono';

  // Spacing scale
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  // Motion budget
  static const quick = Duration(milliseconds: 160);
  static const page = Duration(milliseconds: 220);
}

/// Numbers always use tabular figures: digits keep their width, so scores and
/// counters never jitter while they change.
TextStyle monoText({
  double size = 16,
  FontWeight weight = FontWeight.w600,
  Color color = Grafito.ink,
  double letterSpacing = -0.4,
  double? height,
}) {
  return TextStyle(
    fontFamily: Grafito.mono,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Small uppercase label used to separate sections without adding weight.
TextStyle overline({Color color = Grafito.inkFaint}) {
  return TextStyle(
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.6,
    color: color,
  );
}

ThemeData grafitoTheme() {
  const scheme = ColorScheme.dark(
    primary: Grafito.accent,
    onPrimary: Grafito.accentInk,
    secondary: Grafito.violet,
    onSecondary: Grafito.onDeep,
    surface: Grafito.surface,
    onSurface: Grafito.ink,
    error: Grafito.danger,
    onError: Color(0xFF2A0A0A),
    outline: Grafito.border,
  );

  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: Grafito.canvas,
    textTheme: base.textTheme.apply(
      fontFamily: Grafito.sans,
      bodyColor: Grafito.ink,
      displayColor: Grafito.ink,
    ),
  );
}

/// Soft accent bloom used once per screen. It is pure decoration: it carries no
/// meaning, so it never competes with semantic color.
class GrafitoGlow extends StatelessWidget {
  const GrafitoGlow({
    super.key,
    this.color = Grafito.accent,
    this.alignment = const Alignment(0, -1.1),
  });

  final Color color;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Container(
          height: 320,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: 0.10),
                color.withValues(alpha: 0),
              ],
              radius: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}
