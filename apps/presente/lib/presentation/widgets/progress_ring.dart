import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/campus_theme.dart';

/// Determinate progress ring for `marked / total`. The sweep animates over
/// 400ms with TweenAnimationBuilder; the centred fraction is set in dataStyle
/// with a serif caption underneath. Pure display: it owns no state.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.marked,
    required this.total,
    this.size = 64,
  });

  final int marked;
  final int total;
  final double size;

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
                  ),
                ),
              ),
              // FittedBox so the centred fraction survives a 200% system font
              // instead of overflowing the ring.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$marked/$total', style: dataStyle(size: 15)),
                    Text(
                      'marcados',
                      style: displayStyle(
                        size: 9,
                        color: Campus.inkSoft,
                        fontStyle: FontStyle.italic,
                        height: 1.1,
                      ),
                    ),
                  ],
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
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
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
      track != oldDelegate.track;
}
