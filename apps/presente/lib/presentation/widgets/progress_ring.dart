import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/campus_theme.dart';

/// Determinate progress ring for `marked / total`. The sweep animates over
/// 400ms with TweenAnimationBuilder; the centred fraction is set in dataStyle
/// with a small-caps caption underneath. Pure display: it owns no state.
///
/// The thick stroke (14 on a 96 ring) is the S13 energy pass: the ring reads
/// as a gauge, not as a hairline.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.marked,
    required this.total,
    this.size = 96,
    this.stroke = 14,
  });

  final int marked;
  final int total;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.of(context).disableAnimations;
    final target = total == 0 ? 0.0 : marked / total;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: instant ? Duration.zero : Campus.ring,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: value,
                    color: Campus.burgundy,
                    track: Campus.rule,
                    stroke: stroke,
                  ),
                ),
              ),
              // FittedBox so the centred fraction survives a 200% system font
              // instead of overflowing the ring. No caption inside: the word
              // "marcados" does not fit the hole of a 96px ring, and the card
              // already says it right below.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$marked/$total',
                  style: dataStyle(size: 20, color: Campus.navy),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    // Keep the whole stroke inside the box: radius + stroke/2 <= size/2.
    final radius = size.width / 2 - stroke / 2 - 1;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, paint..color = track);
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      track != oldDelegate.track ||
      stroke != oldDelegate.stroke;
}
