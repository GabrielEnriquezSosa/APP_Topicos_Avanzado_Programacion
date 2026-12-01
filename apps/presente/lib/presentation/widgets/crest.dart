import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/campus_theme.dart';

/// The institutional seal of Presente, drawn in code (D11): double ring, star
/// and laurel branches, monochrome in brass.
///
/// It is pure decoration: it carries no state and no meaning, so it is wrapped
/// in ExcludeSemantics and never reaches the accessibility tree.
class CampusCrest extends StatelessWidget {
  const CampusCrest({super.key, this.size = 40, this.color = Campus.brass});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _CrestPainter(color),
      ),
    );
  }
}

class _CrestPainter extends CustomPainter {
  const _CrestPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 - 1;

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = color;

    // Double ring.
    canvas.drawCircle(center, outerRadius, stroke..strokeWidth = 1.2);
    final innerRadius = outerRadius * 0.82;
    canvas.drawCircle(center, innerRadius, stroke..strokeWidth = 0.7);

    // Star at the core.
    final starRadius = innerRadius * 0.44;
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? starRadius : starRadius * 0.42;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(star, fill);

    // Laurel branches along the lower half of the inner ring.
    final leafRadius = innerRadius * 0.94;
    for (final side in const [-1.0, 1.0]) {
      for (var i = 0; i < 4; i++) {
        final t = (i + 1) / 5;
        // From the bottom of the ring up each side.
        final angle = math.pi / 2 + side * (0.45 + t * 0.75);
        final position =
            center +
            Offset(math.cos(angle) * leafRadius, math.sin(angle) * leafRadius);
        canvas.save();
        canvas.translate(position.dx, position.dy);
        canvas.rotate(angle + side * math.pi / 2);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width * 0.085,
            height: size.width * 0.05,
          ),
          fill,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_CrestPainter oldDelegate) => color != oldDelegate.color;
}

/// A single brass shimmer swept over the crest when the roster is complete.
/// Played once (TweenAnimationBuilder, never looping); when animations are
/// disabled nothing is drawn at all.
class CrestShimmer extends StatelessWidget {
  const CrestShimmer({super.key, required this.enabled, this.size = 40});

  final bool enabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          CampusCrest(size: size),
          if (enabled && !instant)
            TweenAnimationBuilder<double>(
              key: const ValueKey('crest-shimmer'),
              tween: Tween(begin: -0.35, end: 1.35),
              duration: Campus.seal,
              builder: (context, t, _) => CustomPaint(
                size: Size.square(size),
                painter: _ShimmerPainter(t),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  const _ShimmerPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    // The sweep is only visible while t passes through [0, 1]: the band fades
    // in, crosses the seal once and fades out, so nothing rests on screen.
    final visible = math.sin(math.pi * t.clamp(0.0, 1.0));
    if (visible <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    canvas.save();
    canvas.clipPath(
      Path()
        ..addOval(Rect.fromCircle(center: center, radius: size.width / 2 - 1)),
    );
    canvas.translate(center.dx, center.dy);
    canvas.rotate(t * 2 * math.pi);

    final band = size.width * 1.9;
    final paint = Paint()
      ..shader =
          LinearGradient(
            begin: const Alignment(-1, 0),
            end: const Alignment(1, 0),
            colors: [
              Campus.brass.withValues(alpha: 0),
              Campus.brass.withValues(alpha: 0.55 * visible),
              Campus.brass.withValues(alpha: 0),
            ],
            stops: const [0.35, 0.5, 0.65],
          ).createShader(
            Rect.fromCenter(
              center: Offset.zero,
              width: band,
              height: size.height * 1.9,
            ),
          );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset.zero,
        width: band,
        height: size.height * 1.9,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShimmerPainter oldDelegate) => t != oldDelegate.t;
}
