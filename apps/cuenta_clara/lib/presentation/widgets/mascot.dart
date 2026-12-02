import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/session.dart';
import '../theme/kids_theme.dart';
import '../theme/operation_visual.dart';

/// How the block feels right now. The session machine drives it, the painter
/// just draws it.
enum MascotMood { idle, happy, surprised }

/// Bloque — the app's mascot, painted in code (D11): no bundled images,
/// scales to any density, zero licences.
///
/// It is the same sticker the launcher icon shows, brought to life: a rounded
/// square tinted with the colour of the round's operation, the operation's
/// glyph carved in ink at the top, and a face underneath. The glyph never lies
/// about the round, so the character teaches instead of decorating.
///
/// Idle float: a 2.2s sine, ±4px. Skipped entirely when the system disables
/// motion; on feedback the face switches to happy or surprised instead.
class Mascot extends StatefulWidget {
  const Mascot({
    super.key,
    this.mood = MascotMood.idle,
    this.width = 104,
    this.operation = Operation.add,
  });

  final MascotMood mood;
  final double width;
  final Operation operation;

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
    size: Size(widget.width, widget.width * 0.92),
    painter: _MascotPainter(widget.mood, widget.operation),
  );
}

/// Draws the block the same way every sticker in the app is drawn: solid
/// offset shadow, 3px ink outline, flat fill — then the glyph and the face.
class _MascotPainter extends CustomPainter {
  const _MascotPainter(this.mood, this.operation);

  final MascotMood mood;
  final Operation operation;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.26),
    );

    // 1. Solid offset shadow (the sticker block), under everything.
    canvas.drawRRect(
      body.shift(const Offset(0, 6)),
      Paint()..color = Kids.ink.withValues(alpha: 0.16),
    );

    // 2. 3px ink outline, drawn as a slightly larger block behind the fill.
    canvas.drawRRect(body.inflate(3), Paint()..color = Kids.ink);

    // 3. Flat fill in the colour of this round's operation.
    canvas.drawRRect(body, Paint()..color = operation.tint);

    _paintGlyph(canvas, w, h);
    _paintFace(canvas, w, h);
  }

  /// The `+ − × ÷` the round is about, carved in ink: dark-on-saturated keeps
  /// the ~9:1 contrast the palette promises, where white on yellow would not.
  void _paintGlyph(Canvas canvas, double w, double h) {
    final stroke = Paint()
      ..color = Kids.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dot = Paint()..color = Kids.ink;

    final center = Offset(w * 0.50, h * 0.33);
    final arm = w * 0.135;

    switch (operation) {
      case Operation.add:
        canvas.drawLine(
          center.translate(-arm, 0),
          center.translate(arm, 0),
          stroke,
        );
        canvas.drawLine(
          center.translate(0, -arm),
          center.translate(0, arm),
          stroke,
        );
      case Operation.subtract:
        canvas.drawLine(
          center.translate(-arm, 0),
          center.translate(arm, 0),
          stroke,
        );
      case Operation.multiply:
        final d = arm * 0.72;
        canvas.drawLine(
          center.translate(-d, -d),
          center.translate(d, d),
          stroke,
        );
        canvas.drawLine(
          center.translate(d, -d),
          center.translate(-d, d),
          stroke,
        );
      case Operation.divide:
        canvas.drawLine(
          center.translate(-arm, 0),
          center.translate(arm, 0),
          stroke,
        );
        canvas.drawCircle(center.translate(0, -arm * 0.86), w * 0.036, dot);
        canvas.drawCircle(center.translate(0, arm * 0.86), w * 0.036, dot);
    }
  }

  void _paintFace(Canvas canvas, double w, double h) {
    final stroke = Paint()
      ..color = Kids.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = Kids.ink;

    final eyeLeft = Offset(w * 0.40, h * 0.72);
    final eyeRight = Offset(w * 0.60, h * 0.72);
    final mouth = Offset(w * 0.50, h * 0.76);

    switch (mood) {
      case MascotMood.idle:
        canvas.drawCircle(eyeLeft, w * 0.032, fill);
        canvas.drawCircle(eyeRight, w * 0.032, fill);
        canvas.drawArc(
          Rect.fromCenter(center: mouth, width: w * 0.22, height: h * 0.16),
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
          Rect.fromCenter(center: mouth, width: w * 0.26, height: h * 0.20),
          0,
          math.pi,
          true,
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.44, h * 0.76, w * 0.12, h * 0.04),
            const Radius.circular(2),
          ),
          Paint()..color = Kids.surface,
        );
        // Rosy cheeks, lighter so they read on any of the four tints.
        final cheeks = Paint()..color = Kids.surface.withValues(alpha: 0.55);
        canvas.drawCircle(Offset(w * 0.24, h * 0.74), w * 0.05, cheeks);
        canvas.drawCircle(Offset(w * 0.76, h * 0.74), w * 0.05, cheeks);
      case MascotMood.surprised:
        // Round eyes and a round "O" mouth.
        canvas.drawCircle(eyeLeft, w * 0.042, fill);
        canvas.drawCircle(eyeRight, w * 0.042, fill);
        canvas.drawCircle(mouth, w * 0.05, fill);
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.mood != mood || old.operation != operation;
}
