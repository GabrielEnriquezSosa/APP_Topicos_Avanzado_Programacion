import 'package:flutter/material.dart';

import '../../domain/session.dart';
import '../theme/kids_theme.dart';

/// One star per question: filled sun for correct, coral for wrong, soft
/// outline for pending. The count mirrors [SessionState.totalQuestions].
class ProgressStars extends StatelessWidget {
  const ProgressStars({
    super.key,
    required this.correct,
    required this.wrong,
    this.starSize = 18,
    this.spacing = 3,
  });

  final int correct;
  final int wrong;
  final double starSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final answered = correct + wrong;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < SessionState.totalQuestions; i++) ...[
          if (i > 0) SizedBox(width: spacing),
          CustomPaint(
            size: Size.square(starSize),
            painter: KidsStarPainter(
              fill: i < correct
                  ? Kids.sun
                  : i < answered
                  ? Kids.coral
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}

/// The kid star: filled with [fill], or an ink-soft outline when pending.
class KidsStarPainter extends CustomPainter {
  const KidsStarPainter({required this.fill});

  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final path = starPath(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.45,
    );

    if (fill != null) {
      canvas.drawPath(path, Paint()..color = fill!);
    } else {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = Kids.inkSoft,
      );
    }
  }

  @override
  bool shouldRepaint(KidsStarPainter old) => old.fill != fill;
}
