import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/attendance_controller.dart';
import '../state/intro_provider.dart';
import '../theme/campus_theme.dart';

/// Aula Nocturna cover: official ITTUX crest on a white circle over a deep
/// glowing midnight field, geometric wordmark, live group preview with status
/// chips, and a pill gradient CTA. Pure presentation state (D15).
class CoverScreen extends ConsumerWidget {
  const CoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = PulsePalette.of(context);
    final total = ref.watch(attendanceProvider).valueOrNull?.length ?? 0;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(painter: _CoverBackdropPainter(palette)),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Campus.s24,
                        Campus.s16,
                        Campus.s24,
                        Campus.s24,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Crest(palette: palette),
                          const SizedBox(height: Campus.s16),
                          Text(
                            Campus.institutionEyebrow,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: Campus.sans,
                              fontSize: 10,
                              height: 1.6,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.3,
                              color: palette.ink3,
                            ),
                          ),
                          const SizedBox(height: Campus.s8),
                          // Single unbreakable wordmark scales down cleanly
                          // instead of overflowing at 200% system font.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'ASISTEC',
                              style: TextStyle(
                                fontFamily: Campus.sans,
                                fontSize: 44,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.42,
                                color: palette.ink,
                              ),
                            ),
                          ),
                          const SizedBox(height: Campus.s14),
                          _CareerPill(palette: palette),
                          const SizedBox(height: Campus.s20),
                          _GroupPreview(palette: palette, total: total),
                          const SizedBox(height: Campus.s20),
                          _CoverCta(
                            palette: palette,
                            onPressed: () =>
                                ref.read(showIntroProvider.notifier).state =
                                    false,
                          ),
                          const SizedBox(height: Campus.s16),
                          Text(
                            Campus.institutionFoot,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: Campus.sans,
                              fontSize: 11,
                              letterSpacing: 0.22,
                              color: palette.ink3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The official circular crest of the Instituto Tecnológico de Tuxtepec on a
/// white surface (D14): never recolored, cropped or distorted.
class _Crest extends StatelessWidget {
  const _Crest({required this.palette});

  final PulsePalette palette;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Escudo del Instituto Tecnológico de Tuxtepec',
      child: Container(
        width: 112,
        height: 112,
        padding: const EdgeInsets.all(Campus.s8),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: palette.isDark
                ? Colors.white.withValues(alpha: 0.85)
                : const Color(0xFFDEE8F8),
          ),
          boxShadow: palette.isDark
              ? [
                  BoxShadow(
                    color: palette.accent.withValues(alpha: 0.55),
                    blurRadius: 44,
                    spreadRadius: -14,
                    offset: const Offset(0, 18),
                  ),
                  BoxShadow(
                    color: palette.accentBright.withValues(alpha: 0.34),
                    blurRadius: 68,
                    spreadRadius: -10,
                  ),
                ]
              : [
                  BoxShadow(
                    color: palette.accent.withValues(alpha: 0.38),
                    blurRadius: 40,
                    spreadRadius: -18,
                    offset: const Offset(0, 18),
                  ),
                ],
        ),
        child: Image.asset(
          'assets/images/logo_ittux.png',
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _CareerPill extends StatelessWidget {
  const _CareerPill({required this.palette});

  final PulsePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: Campus.s6),
      decoration: BoxDecoration(
        color: palette.isDark ? const Color(0x1794A3B8) : palette.surface,
        border: Border.all(color: palette.lineStrong),
        borderRadius: BorderRadius.circular(Campus.radiusPill),
      ),
      child: Text(
        Campus.careerLabel,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: Campus.sans,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.12,
          color: palette.ink2,
        ),
      ),
    );
  }
}

class _GroupPreview extends StatelessWidget {
  const _GroupPreview({required this.palette, required this.total});

  final PulsePalette palette;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: palette.isDark ? null : palette.surface,
        gradient: palette.isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  palette.surface2.withValues(alpha: 0.92),
                  palette.surface.withValues(alpha: 0.92),
                ],
              )
            : null,
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(Campus.radiusPreview),
        boxShadow: palette.isDark
            ? null
            : [
                BoxShadow(
                  color: palette.ink.withValues(alpha: 0.08),
                  blurRadius: 28,
                  spreadRadius: -20,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'ESTADO DEL GRUPO',
                  style: TextStyle(
                    fontFamily: Campus.sans,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.99,
                    color: palette.ink2,
                  ),
                ),
              ),
              const SizedBox(width: Campus.s8),
              _LiveBadge(palette: palette),
            ],
          ),
          const SizedBox(height: Campus.s10),
          Row(
            children: [
              _StateChip(
                label: 'Presente',
                icon: Icons.check_rounded,
                role: palette.presentRole,
              ),
              const SizedBox(width: Campus.s6),
              _StateChip(
                label: 'Retardo',
                icon: Icons.schedule_rounded,
                role: palette.lateRole,
              ),
              const SizedBox(width: Campus.s6),
              _StateChip(
                label: 'Ausente',
                icon: Icons.close_rounded,
                role: palette.absentRole,
              ),
            ],
          ),
          const SizedBox(height: Campus.s10),
          Text(
            formatTodayLabel(),
            style: TextStyle(
              fontFamily: Campus.sans,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.12,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${Campus.groupLabel} · $total '
            '${total == 1 ? 'alumno' : 'alumnos'} en lista',
            style: tabularStyle(
              size: 10.5,
              weight: FontWeight.w600,
              letterSpacing: 0,
              color: palette.ink3,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge({required this.palette});

  final PulsePalette palette;

  @override
  Widget build(BuildContext context) {
    final liveColor = palette.presentRole.bright;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: liveColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: liveColor.withValues(alpha: 0.24),
                spreadRadius: 3,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'en vivo',
          style: tabularStyle(
            size: 10,
            weight: FontWeight.w700,
            letterSpacing: 0.2,
            color: liveColor,
          ),
        ),
      ],
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({
    required this.label,
    required this.icon,
    required this.role,
  });

  final String label;
  final IconData icon;
  final StatusVisual role;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Campus.s4, vertical: 7),
        decoration: BoxDecoration(
          color: role.badgeBg,
          border: Border.all(color: role.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11, color: role.badgeInk),
              const SizedBox(width: 5),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                  color: role.badgeInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill gradient primary CTA matching `.cta` in `02-aula-nocturna.html`.
class _CoverCta extends StatelessWidget {
  const _CoverCta({required this.palette, required this.onPressed});

  final PulsePalette palette;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final gradient = palette.isDark
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF38DDF1),
              palette.accentBright,
              palette.accent,
            ],
            stops: const [0.0, 0.45, 1.0],
          )
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.accent, palette.accentBright],
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(Campus.radiusPill),
        boxShadow: [
          BoxShadow(
            color: (palette.isDark ? palette.accentBright : palette.accent)
                .withValues(alpha: palette.isDark ? 0.45 : 0.35),
            blurRadius: 30,
            spreadRadius: -12,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(Campus.radiusPill),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: double.infinity,
              minHeight: 54,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Iniciar pase de lista',
                      style: TextStyle(
                        fontFamily: Campus.sans,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.08,
                        color: palette.primaryInk,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: palette.primaryInk,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Layered radial glow backdrop matching `.phone--cover` and `.cover-glow` in
/// `02-aula-nocturna.html` for both dark (Aula Nocturna) and light themes.
class _CoverBackdropPainter extends CustomPainter {
  const _CoverBackdropPainter(this.palette);

  final PulsePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final full = Offset.zero & size;
    final isDark = palette.isDark;

    if (isDark) {
      canvas.drawRect(
        full,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0A1122),
              palette.canvas,
              palette.canvasDeep,
            ],
            stops: const [0, 0.56, 1],
          ).createShader(full),
      );
      _glow(
        canvas,
        size,
        0.50,
        0.17,
        0.59,
        0.28,
        const Color(0xFF06B6D4),
        0.30,
      );
      _glow(
        canvas,
        size,
        0.84,
        0.60,
        0.72,
        0.27,
        const Color(0xFF10B981),
        0.18,
      );
      _glow(
        canvas,
        size,
        0.10,
        0.80,
        0.56,
        0.23,
        const Color(0xFF22D3EE),
        0.13,
      );
    } else {
      canvas.drawRect(
        full,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, palette.canvas, palette.canvasDeep],
            stops: const [0, 0.58, 1],
          ).createShader(full),
      );
      _glow(
        canvas,
        size,
        0.50,
        0.17,
        0.59,
        0.28,
        const Color(0xFF2563EB),
        0.14,
      );
      _glow(
        canvas,
        size,
        0.84,
        0.60,
        0.72,
        0.27,
        const Color(0xFF059669),
        0.10,
      );
      _glow(
        canvas,
        size,
        0.10,
        0.80,
        0.56,
        0.23,
        const Color(0xFF4F46E5),
        0.10,
      );
    }
  }

  void _glow(
    Canvas canvas,
    Size size,
    double cx,
    double cy,
    double rx,
    double ry,
    Color color,
    double alpha,
  ) {
    final rect = Rect.fromCenter(
      center: Offset(size.width * cx, size.height * cy),
      width: size.width * rx * 2,
      height: size.height * ry * 2,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.72],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_CoverBackdropPainter oldDelegate) {
    return oldDelegate.palette.isDark != palette.isDark;
  }
}
