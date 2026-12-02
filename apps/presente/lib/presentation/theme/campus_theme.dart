import 'package:flutter/material.dart';

import '../../domain/student.dart';

/// Aula Nocturna — dark-first tech-campus visual tokens for Presente with a
/// cohesive Campus Pulse light theme counterpart.
///
/// Material 3 stays as *behavior*; the skin is driven by [PulsePalette] and
/// [StatusVisual] so every surface, ink, glow, badge, and status avatar stays
/// synchronized across dark and light modes.
abstract final class Campus {
  static const String sans = 'Inter';

  static const String institutionEyebrow =
      'S.E.P. · TECNOLÓGICO NACIONAL DE MÉXICO';
  static const String institutionFoot = 'Instituto Tecnológico de Tuxtepec';
  static const String careerLabel = 'Ing. en Sistemas Computacionales (ISC)';
  static const String groupLabel = 'ISC · 3er semestre';

  // Shape tokens
  static const double radiusTile = 14.0;
  static const double radiusRow = 12.0;
  static const double radiusTelemetry = 16.0;
  static const double radiusPreview = 18.0;
  static const double radiusControl = 13.0;
  static const double radiusPill = 999.0;
  static const double radiusSheet = 26.0;

  // Spacing scale
  static const double s4 = 4.0;
  static const double s6 = 6.0;
  static const double s8 = 8.0;
  static const double s10 = 10.0;
  static const double s12 = 12.0;
  static const double s14 = 14.0;
  static const double s16 = 16.0;
  static const double s18 = 18.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;

  // Motion budget
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration state = Duration(milliseconds: 180);
  static const Duration bar = Duration(milliseconds: 240);
}

/// Complete visual role for one attendance status: main hue, bright glyph hue,
/// border, ambient glow, badge pill colors, and circular avatar gradient.
@immutable
class StatusVisual {
  const StatusVisual({
    required this.main,
    required this.bright,
    required this.border,
    required this.glow,
    required this.badgeBg,
    required this.badgeInk,
    required this.avatarStart,
    required this.avatarEnd,
    required this.avatarInk,
  });

  final Color main;
  final Color bright;
  final Color border;
  final Color glow;
  final Color badgeBg;
  final Color badgeInk;
  final Color avatarStart;
  final Color avatarEnd;
  final Color avatarInk;

  static StatusVisual lerp(StatusVisual a, StatusVisual b, double t) {
    return StatusVisual(
      main: Color.lerp(a.main, b.main, t)!,
      bright: Color.lerp(a.bright, b.bright, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      glow: Color.lerp(a.glow, b.glow, t)!,
      badgeBg: Color.lerp(a.badgeBg, b.badgeBg, t)!,
      badgeInk: Color.lerp(a.badgeInk, b.badgeInk, t)!,
      avatarStart: Color.lerp(a.avatarStart, b.avatarStart, t)!,
      avatarEnd: Color.lerp(a.avatarEnd, b.avatarEnd, t)!,
      avatarInk: Color.lerp(a.avatarInk, b.avatarInk, t)!,
    );
  }
}

@immutable
class PulsePalette extends ThemeExtension<PulsePalette> {
  const PulsePalette({
    required this.isDark,
    required this.canvas,
    required this.canvasDeep,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.inputFill,
    required this.line,
    required this.lineStrong,
    required this.accent,
    required this.accentBright,
    required this.accentRing,
    required this.accentSoft,
    required this.primaryInk,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.presentRole,
    required this.lateRole,
    required this.absentRole,
    required this.snackbarBg,
    required this.snackbarBorder,
    required this.snackbarFg,
    required this.snackbarAction,
  });

  final bool isDark;
  final Color canvas;
  final Color canvasDeep;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color inputFill;
  final Color line;
  final Color lineStrong;

  final Color accent;
  final Color accentBright;
  final Color accentRing;
  final Color accentSoft;
  final Color primaryInk;

  final Color ink;
  final Color ink2;
  final Color ink3;

  final StatusVisual presentRole;
  final StatusVisual lateRole;
  final StatusVisual absentRole;

  final Color snackbarBg;
  final Color snackbarBorder;
  final Color snackbarFg;
  final Color snackbarAction;

  StatusVisual roleFor(AttendanceStatus status) {
    if (status == AttendanceStatus.present) return presentRole;
    if (status == AttendanceStatus.late) return lateRole;
    return absentRole;
  }

  /// Direction 02 — Aula Nocturna (dark default).
  static const dark = PulsePalette(
    isDark: true,
    canvas: Color(0xFF090E1A),
    canvasDeep: Color(0xFF070C16),
    surface: Color(0xFF131C31),
    surface2: Color(0xFF1B2642),
    surface3: Color(0xFF111A2E),
    inputFill: Color(0xFF0B1222),
    line: Color(0x2994A3B8),
    lineStrong: Color(0x4D94A3B8),
    accent: Color(0xFF06B6D4),
    accentBright: Color(0xFF22D3EE),
    accentRing: Color(0xFF67E8F9),
    accentSoft: Color(0x2422D3EE),
    primaryInk: Color(0xFF042F2E),
    ink: Color(0xFFF8FAFC),
    ink2: Color(0xFFCBD5E1),
    ink3: Color(0xFF94A3B8),
    presentRole: StatusVisual(
      main: Color(0xFF10B981),
      bright: Color(0xFF34D399),
      border: Color(0x8C34D399),
      glow: Color(0x5710B981),
      badgeBg: Color(0x2E10B981),
      badgeInk: Color(0xFF6EE7B7),
      avatarStart: Color(0xFF34D399),
      avatarEnd: Color(0xFF10B981),
      avatarInk: Color(0xFF04231A),
    ),
    lateRole: StatusVisual(
      main: Color(0xFFF59E0B),
      bright: Color(0xFFFBBF24),
      border: Color(0x8CFBBF24),
      glow: Color(0x57F59E0B),
      badgeBg: Color(0x2EF59E0B),
      badgeInk: Color(0xFFFCD34D),
      avatarStart: Color(0xFFFCD34D),
      avatarEnd: Color(0xFFF59E0B),
      avatarInk: Color(0xFF2B1B02),
    ),
    absentRole: StatusVisual(
      main: Color(0xFFF43F5E),
      bright: Color(0xFFFB7185),
      border: Color(0x8CFB7185),
      glow: Color(0x4DF43F5E),
      badgeBg: Color(0x2EF43F5E),
      badgeInk: Color(0xFFFDA4AF),
      avatarStart: Color(0xFFFB7185),
      avatarEnd: Color(0xFFF43F5E),
      avatarInk: Color(0xFF31060F),
    ),
    snackbarBg: Color(0xFF1B2642),
    snackbarBorder: Color(0x6622D3EE),
    snackbarFg: Color(0xFFCBD5E1),
    snackbarAction: Color(0xFF67E8F9),
  );

  /// Light counterpart (Campus Pulse tokens inside 02-aula-nocturna.html).
  static const light = PulsePalette(
    isDark: false,
    canvas: Color(0xFFF2F6FC),
    canvasDeep: Color(0xFFE8EFFA),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF8FAFF),
    surface3: Color(0xFFFFFFFF),
    inputFill: Color(0xFFFFFFFF),
    line: Color(0xFFE2EAF4),
    lineStrong: Color(0xFFCBD5E1),
    accent: Color(0xFF2563EB),
    accentBright: Color(0xFF1D4ED8),
    accentRing: Color(0xFF1D4ED8),
    accentSoft: Color(0xFFEAF1FF),
    primaryInk: Color(0xFFFFFFFF),
    ink: Color(0xFF0F172A),
    ink2: Color(0xFF334155),
    ink3: Color(0xFF5A6A80),
    presentRole: StatusVisual(
      main: Color(0xFF059669),
      bright: Color(0xFF047857),
      border: Color(0x5C059669),
      glow: Color(0x1A059669),
      badgeBg: Color(0xFFD1FAE5),
      badgeInk: Color(0xFF047857),
      avatarStart: Color(0xFF34D399),
      avatarEnd: Color(0xFF059669),
      avatarInk: Color(0xFFFFFFFF),
    ),
    lateRole: StatusVisual(
      main: Color(0xFFD97706),
      bright: Color(0xFF92400E),
      border: Color(0x66D97706),
      glow: Color(0x1AD97706),
      badgeBg: Color(0xFFFEF3C7),
      badgeInk: Color(0xFF92400E),
      avatarStart: Color(0xFFFBBF24),
      avatarEnd: Color(0xFFD97706),
      avatarInk: Color(0xFF2B1B02),
    ),
    absentRole: StatusVisual(
      main: Color(0xFFE11D48),
      bright: Color(0xFFBE123C),
      border: Color(0x5CE11D48),
      glow: Color(0x1AE11D48),
      badgeBg: Color(0xFFFFE4E6),
      badgeInk: Color(0xFFBE123C),
      avatarStart: Color(0xFFFB7185),
      avatarEnd: Color(0xFFE11D48),
      avatarInk: Color(0xFFFFFFFF),
    ),
    snackbarBg: Color(0xFF0F172A),
    snackbarBorder: Color(0x00000000),
    snackbarFg: Color(0xFFF8FAFC),
    snackbarAction: Color(0xFF93C5FD),
  );

  static PulsePalette of(BuildContext context) {
    return Theme.of(context).extension<PulsePalette>() ?? dark;
  }

  @override
  PulsePalette copyWith({
    bool? isDark,
    Color? canvas,
    Color? canvasDeep,
    Color? surface,
    Color? surface2,
    Color? surface3,
    Color? inputFill,
    Color? line,
    Color? lineStrong,
    Color? accent,
    Color? accentBright,
    Color? accentRing,
    Color? accentSoft,
    Color? primaryInk,
    Color? ink,
    Color? ink2,
    Color? ink3,
    StatusVisual? presentRole,
    StatusVisual? lateRole,
    StatusVisual? absentRole,
    Color? snackbarBg,
    Color? snackbarBorder,
    Color? snackbarFg,
    Color? snackbarAction,
  }) {
    return PulsePalette(
      isDark: isDark ?? this.isDark,
      canvas: canvas ?? this.canvas,
      canvasDeep: canvasDeep ?? this.canvasDeep,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      inputFill: inputFill ?? this.inputFill,
      line: line ?? this.line,
      lineStrong: lineStrong ?? this.lineStrong,
      accent: accent ?? this.accent,
      accentBright: accentBright ?? this.accentBright,
      accentRing: accentRing ?? this.accentRing,
      accentSoft: accentSoft ?? this.accentSoft,
      primaryInk: primaryInk ?? this.primaryInk,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      presentRole: presentRole ?? this.presentRole,
      lateRole: lateRole ?? this.lateRole,
      absentRole: absentRole ?? this.absentRole,
      snackbarBg: snackbarBg ?? this.snackbarBg,
      snackbarBorder: snackbarBorder ?? this.snackbarBorder,
      snackbarFg: snackbarFg ?? this.snackbarFg,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  @override
  PulsePalette lerp(covariant ThemeExtension<PulsePalette>? other, double t) {
    if (other is! PulsePalette) return this;
    return PulsePalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      canvasDeep: Color.lerp(canvasDeep, other.canvasDeep, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      surface3: Color.lerp(surface3, other.surface3, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      line: Color.lerp(line, other.line, t)!,
      lineStrong: Color.lerp(lineStrong, other.lineStrong, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentBright: Color.lerp(accentBright, other.accentBright, t)!,
      accentRing: Color.lerp(accentRing, other.accentRing, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      primaryInk: Color.lerp(primaryInk, other.primaryInk, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      presentRole: StatusVisual.lerp(presentRole, other.presentRole, t),
      lateRole: StatusVisual.lerp(lateRole, other.lateRole, t),
      absentRole: StatusVisual.lerp(absentRole, other.absentRole, t),
      snackbarBg: Color.lerp(snackbarBg, other.snackbarBg, t)!,
      snackbarBorder: Color.lerp(snackbarBorder, other.snackbarBorder, t)!,
      snackbarFg: Color.lerp(snackbarFg, other.snackbarFg, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
    );
  }
}

const List<String> _weekdaysEs = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const List<String> _monthsEs = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// Formats the current local date in natural Spanish, e.g. "Martes 1 de diciembre".
String formatTodayLabel([DateTime? date]) {
  final now = date ?? DateTime.now();
  return '${_weekdaysEs[now.weekday - 1]} ${now.day} de ${_monthsEs[now.month - 1]}';
}

/// Computes up to two uppercase initials for a student's name.
String studentInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final word = parts.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// Tabular numerals style for counters, telemetry ratios, and percentages.
TextStyle tabularStyle({
  double size = 12.5,
  FontWeight weight = FontWeight.w700,
  double letterSpacing = -0.15,
  double? height,
  required Color color,
}) {
  return TextStyle(
    fontFamily: Campus.sans,
    fontSize: size,
    height: height,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

ThemeData campusTheme({Brightness brightness = Brightness.dark}) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? PulsePalette.dark : PulsePalette.light;

  final scheme = isDark
      ? ColorScheme.dark(
          primary: palette.accentBright,
          onPrimary: palette.primaryInk,
          secondary: palette.accent,
          onSecondary: palette.primaryInk,
          surface: palette.surface,
          onSurface: palette.ink,
          error: palette.absentRole.main,
          onError: palette.primaryInk,
          outline: palette.lineStrong,
        )
      : ColorScheme.light(
          primary: palette.accent,
          onPrimary: palette.primaryInk,
          secondary: palette.accentBright,
          onSecondary: palette.primaryInk,
          surface: palette.surface,
          onSurface: palette.ink,
          error: palette.absentRole.main,
          onError: palette.primaryInk,
          outline: palette.lineStrong,
        );

  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    colorScheme: scheme,
  );

  return base.copyWith(
    scaffoldBackgroundColor: palette.canvas,
    extensions: [palette],
    textTheme: base.textTheme.apply(
      fontFamily: Campus.sans,
      bodyColor: palette.ink,
      displayColor: palette.ink,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.snackbarBg,
      contentTextStyle: TextStyle(
        fontFamily: Campus.sans,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: palette.snackbarFg,
      ),
      actionTextColor: palette.snackbarAction,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
