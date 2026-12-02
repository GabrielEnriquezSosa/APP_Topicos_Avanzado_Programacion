import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/session.dart';
import '../state/session_controller.dart';
import '../theme/kids_theme.dart';
import '../widgets/mascot.dart';
import '../widgets/press_bounce.dart';
import '../widgets/progress_stars.dart';

/// Screen 3 of 3: the wrap-up.
///
/// Kids don't read stats: the headline is always kind, three big stars carry
/// the verdict, the score is one number, and both buttons start with words
/// they already know.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final notifier = ref.read(sessionProvider.notifier);
    final accuracy = session.accuracy;
    final stars = accuracy >= 0.9
        ? 3
        : accuracy >= 0.7
        ? 2
        : 1;
    // Never congratulate a child who missed everything: the headline and the
    // mascot have to agree with the score, or the screen lies to them. And a
    // red zero reads as punishment, so the number stays in ink.
    final headline = accuracy >= 0.9
        ? '¡Increíble!'
        : accuracy >= 0.7
        ? '¡Muy bien!'
        : accuracy >= 0.4
        ? '¡Bien hecho!'
        : '¡Otra vez!';
    final mood = accuracy >= 0.7 ? MascotMood.happy : MascotMood.idle;

    return Scaffold(
      body: KidsCanvas(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Kids.s24,
              Kids.s16,
              Kids.s24,
              Kids.s24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: Kids.s8),
                            Center(
                              child: Mascot(
                                mood: mood,
                                width: 120,
                                operation: session.operation,
                              ),
                            ),
                            const SizedBox(height: Kids.s8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                headline,
                                textAlign: TextAlign.center,
                                style: numberStyle(
                                  size: 44,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: Kids.s16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < 3; i++) ...[
                                  if (i > 0) const SizedBox(width: Kids.s12),
                                  CustomPaint(
                                    size: const Size.square(52),
                                    painter: KidsStarPainter(
                                      fill: i < stars ? Kids.sun : null,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: Kids.s24),
                            // The score is the loudest element on screen, so it
                            // scales down instead of overflowing when the system
                            // font is huge.
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    '${session.correct}',
                                    style: numberStyle(
                                      size: 76,
                                      weight: FontWeight.w800,
                                      color: Kids.ink,
                                    ),
                                  ),
                                  const SizedBox(width: Kids.s8),
                                  Text(
                                    'de ${SessionState.totalQuestions}',
                                    style: numberStyle(
                                      size: 26,
                                      weight: FontWeight.w600,
                                      color: Kids.inkSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                PressBounce(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                    notifier.start();
                  },
                  pressedScale: 0.96,
                  label: 'Jugar otra vez',
                  child: Sticker(
                    color: Kids.coral,
                    background: Kids.coral,
                    radius: Kids.radiusPill,
                    child: SizedBox(
                      height: 68,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Kids.s24,
                            ),
                            child: Text(
                              'Otra vez',
                              style: numberStyle(
                                size: 28,
                                weight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Kids.s12),
                PressBounce(
                  onTap: notifier.backToSetup,
                  pressedScale: 0.96,
                  label: 'Cambiar de modo',
                  child: Sticker(
                    color: Kids.ink,
                    radius: Kids.radiusPill,
                    child: SizedBox(
                      height: 60,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Kids.s24,
                            ),
                            child: Text(
                              'Cambiar modo',
                              style: numberStyle(
                                size: 24,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
