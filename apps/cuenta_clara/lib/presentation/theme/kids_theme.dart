import 'dart:math';

import 'package:flutter/material.dart';

/// Kids — the preschool visual language of Cuenta Clara.
///
/// Material 3 stays as *behaviour* (navigation, states, accessibility); the
/// skin is fully replaced: a warm cream canvas washed with a soft sky
/// gradient, a saturated five-colour palette, rounded Baloo 2 typography and
/// the signature sticker look (3px coloured border + solid offset shadow,
/// never a blurry one). Every widget reads its values from these tokens; no
/// widget hardcodes a colour.
abstract final class Kids {
  // Surfaces
  static const canvas = Color(0xFFFFF7E8);
  static const skyTop = Color(0xFFBFE9FF);
  static const surface = Color(0xFFFFFFFF);

  // Ink
  static const ink = Color(0xFF3B2F2A);
  static const inkSoft = Color(0xFF7A6A62);

  // Accents
  static const sun = Color(0xFFFFC93C);
  static const coral = Color(0xFFFF6B6B);
  static const grass = Color(0xFF46C878);
  static const grape = Color(0xFF9B5DE5);
  static const sky = Color(0xFF3EC6F0);

  // Shape
  static const radiusCard = 28.0;
  static const radiusKey = 22.0;
  static const radiusPill = 36.0;

  // Spacing scale
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  // Motion budget
  static const micro = Duration(milliseconds: 160);
  static const page = Duration(milliseconds: 240);
  static const celebration = Duration(milliseconds: 700);

  // Type family, bundled as an asset: the classroom demo has no wifi.
  static const family = 'Baloo2';

  /// Signature sticker shadow: a solid offset block, never a blur.
  static List<BoxShadow> stickerShadow({double dy = 6}) => [
    BoxShadow(
      color: ink.withValues(alpha: 0.16),
      offset: Offset(0, dy),
      blurRadius: 0,
    ),
  ];
}

/// Numbers use Baloo 2 with tabular figures: digits keep their width, so the
/// answer box and the scores never jitter while they change.
TextStyle numberStyle({
  double size = 16,
  Color color = Kids.ink,
  FontWeight weight = FontWeight.w700,
}) {
  return TextStyle(
    fontFamily: Kids.family,
    fontSize: size,
    fontWeight: weight,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Small label used to separate sections without shouting at a kid.
TextStyle label({Color color = Kids.inkSoft, double size = 12}) {
  return TextStyle(
    fontFamily: Kids.family,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4,
    color: color,
  );
}

ThemeData kidsTheme() {
  const scheme = ColorScheme.light(
    primary: Kids.coral,
    onPrimary: Colors.white,
    secondary: Kids.sun,
    onSecondary: Kids.ink,
    surface: Kids.surface,
    onSurface: Kids.ink,
    error: Kids.coral,
    onError: Colors.white,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme);

  return base.copyWith(
    scaffoldBackgroundColor: Kids.canvas,
    textTheme: base.textTheme.apply(
      fontFamily: Kids.family,
      bodyColor: Kids.ink,
      displayColor: Kids.ink,
    ),
  );
}

/// Soft vertical wash behind every screen: the sky fades into the cream
/// canvas. Pure decoration, so it carries no meaning.
class KidsCanvas extends StatelessWidget {
  const KidsCanvas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Kids.skyTop, Kids.canvas],
          stops: [0, 0.55],
        ),
      ),
      child: child,
    );
  }
}

/// The signature look: white card, 3px coloured border, solid offset shadow.
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.child,
    this.color = Kids.ink,
    this.background = Kids.surface,
    this.radius = Kids.radiusCard,
    this.padding,
  });

  final Widget child;
  final Color color;
  final Color background;
  final double radius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color, width: 3),
        boxShadow: Kids.stickerShadow(),
      ),
      child: child,
    );
  }
}

/// A five-point star centred on [center]. Shared by the burst, the progress
/// row and the summary so every star on screen is literally the same shape.
Path starPath(Offset center, double radius) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final angle = -pi / 2 + i * pi / 5;
    final r = i.isEven ? radius : radius * 0.45;
    final point = Offset(
      center.dx + cos(angle) * r,
      center.dy + sin(angle) * r,
    );
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  return path..close();
}
