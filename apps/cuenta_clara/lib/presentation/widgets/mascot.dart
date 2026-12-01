import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/kids_theme.dart';

/// How the cloud feels right now. The session machine drives it, the painter
/// just draws it.
enum MascotMood { idle, happy, surprised }

/// Nube — the app's mascot, painted in code (D11): no bundled images, scales
/// to any density, zero licences.
///
/// Idle float: a 2.2s sine, ±4px. Skipped entirely when the system disables
/// motion; on feedback the face switches to happy or surprised instead.
class Mascot extends StatefulWidget {
  const Mascot({super.key, this.mood = MascotMood.idle, this.width = 104});

  final MascotMood mood;
  final double width;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    if (reduce) {
      if (_float.isAnimating) _float.stop();
      return _face();
    }
    if (!_float.isAnimating) _float.repeat();

    return AnimatedBuilder(
      animation: _float,
      builder: (context, child) {
        final dy = math.sin(_float.value * 2 * math.pi) * 4;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: _face(),
    );
  }

  Widget _face() => CustomPaint(
    size: Size(widget.width, widget.width * 0.78),
    painter: _MascotPainter(widget.mood),
  );
}

/// Draws the cloud three times over: shadow block, ink outline, white fill —
/// the same sticker look as every card, then the face on top.
class _MascotPainter extends CustomPainter {
  const _MascotPainter(this.mood);

  final MascotMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // (centre, rx, ry) of every puff that makes the rounded silhouette.
    final puffs = <(Offset, double, double)>[
      (Offset(w * 0.50, h * 0.62), w * 0.40, h * 0.26),
      (Offset(w * 0.27, h * 0.46), w * 0.16, w * 0.16),
      (Offset(w * 0.50, h * 0.34), w * 0.21, w * 0.21),
      (Offset(w * 0.73, h * 0.46), w * 0.15, w * 0.15),
    ];

    void drawAll(double grow, Paint paint) {
      for (final (center, rx, ry) in puffs) {
        canvas.drawOval(
          Rect.fromCenter(
            center: center,
            width: (rx + grow) * 2,
            height: (ry + grow) * 2,
          ),
          paint,
        );
      }
    }

    // 1. Solid offset shadow (the sticker block), under everything.
    final shadow = Paint()..color = Kids.ink.withValues(alpha: 0.16);
    canvas.save();
    canvas.translate(0, 6);
    drawAll(3, shadow);
    canvas.restore();

    // 2. 3px ink outline.
    drawAll(3, Paint()..color = Kids.ink);

    // 3. White fill.
    drawAll(0, Paint()..color = Kids.surface);

    // 4. The face.
    final stroke = Paint()
      ..color = Kids.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = Kids.ink;

    final eyeLeft = Offset(w * 0.40, h * 0.55);
    final eyeRight = Offset(w * 0.60, h * 0.55);

    switch (mood) {
      case MascotMood.idle:
        canvas.drawCircle(eyeLeft, w * 0.035, fill);
        canvas.drawCircle(eyeRight, w * 0.035, fill);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.58),
            width: w * 0.24,
            height: h * 0.24,
          ),
          math.pi * 0.15,
          math.pi * 0.7,
          false,
          stroke,
        );
      case MascotMood.happy:
        // Arc eyes (an ∩ each) and an open smile with a hint of teeth.
        canvas.drawArc(
          Rect.fromCenter(center: eyeLeft, width: w * 0.10, height: w * 0.10),
          math.pi,
          math.pi,
          false,
          stroke,
        );
        canvas.drawArc(
          Rect.fromCenter(center: eyeRight, width: w * 0.10, height: w * 0.10),
          math.pi,
          math.pi,
          false,
          stroke,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.58),
            width: w * 0.28,
            height: h * 0.28,
          ),
          0,
          math.pi,
          true,
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.44, h * 0.58, w * 0.12, h * 0.05),
            const Radius.circular(2),
          ),
          Paint()..color = Kids.surface,
        );
        // Rosy cheeks.
        final cheeks = Paint()..color = Kids.coral.withValues(alpha: 0.55);
        canvas.drawCircle(Offset(w * 0.24, h * 0.60), w * 0.05, cheeks);
        canvas.drawCircle(Offset(w * 0.76, h * 0.60), w * 0.05, cheeks);
      case MascotMood.surprised:
        // Round eyes and a round "O" mouth.
        canvas.drawCircle(eyeLeft, w * 0.045, fill);
        canvas.drawCircle(eyeRight, w * 0.045, fill);
        canvas.drawCircle(Offset(w * 0.50, h * 0.62), w * 0.05, fill);
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) => old.mood != mood;
}
