import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/kids_theme.dart';

/// Celebration overlay: 12 stars fly out from the centre, spin and fade over
/// 700ms.
///
/// The screen mounts it keyed by the answered count, so every correct answer
/// builds a fresh state and the burst replays from zero. Pure decoration: an
/// IgnorePointer overlay that carries no information a kid needs to tap.
class Starburst extends StatefulWidget {
  const Starburst({super.key, this.size = 320});

  final double size;

  @override
  State<Starburst> createState() => _StarburstState();
}

class _StarburstState extends State<Starburst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: Kids.celebration,
  )..forward();

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _burst,
      builder: (context, _) => CustomPaint(
        size: Size.square(widget.size),
        painter: _BurstPainter(_burst.value),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.progress);

  final double progress;

  static const _colors = [
    Kids.sun,
    Kids.coral,
    Kids.grass,
    Kids.grape,
    Kids.sky,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final center = Offset(size.width / 2, size.height / 2);
    final travel = Curves.easeOut.transform(progress);
    final distance = 24 + (size.width * 0.44 - 24) * travel;
    final opacity = 1 - progress;

    for (var i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + i * math.pi / 6;
      final position =
          center + Offset(math.cos(angle), math.sin(angle)) * distance;
      final spin = progress * 2 * math.pi * (i.isEven ? 1 : -1);

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(spin);
      canvas.drawPath(
        starPath(Offset.zero, 13),
        Paint()..color = _colors[i % _colors.length].withValues(alpha: opacity),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.progress != progress;
}
