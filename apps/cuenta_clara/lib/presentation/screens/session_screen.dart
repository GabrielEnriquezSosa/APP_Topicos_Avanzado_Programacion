import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/session.dart';
import '../state/session_controller.dart';
import '../theme/kids_theme.dart';
import '../widgets/mascot.dart';
import '../widgets/press_bounce.dart';
import '../widgets/progress_stars.dart';
import '../widgets/starburst.dart';

/// Screen 2 of 3: the session loop.
///
/// The same deliberate decisions as before, dressed for preschool:
/// 1. The keypad is ours, not the system one: digits stay in the thumb zone
///    and the grid never shifts the layout.
/// 2. Feedback uses four channels at once (color, mascot mood, text, haptics)
///    so it is never color-only.
/// 3. The feedback slot keeps its height when empty, so answering never makes
///    the question jump.
class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final notifier = ref.read(sessionProvider.notifier);
    final reduce = MediaQuery.of(context).disableAnimations;
    final isFeedback = session.phase == Phase.feedback;
    final isCorrect = session.lastWasCorrect;
    final question = session.question;
    final mood = !isFeedback
        ? MascotMood.idle
        : isCorrect
        ? MascotMood.happy
        : MascotMood.surprised;

    return Scaffold(
      body: KidsCanvas(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Kids.s16,
              Kids.s8,
              Kids.s16,
              Kids.s12,
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    Row(
                      children: [
                        PressBounce(
                          onTap: notifier.backToSetup,
                          label: 'Salir de la sesión',
                          child: Sticker(
                            color: Kids.ink,
                            radius: 16,
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 24,
                                  color: Kids.inkSoft,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: ProgressStars(
                              correct: session.correct,
                              wrong: session.wrong,
                            ),
                          ),
                        ),
                        // Balances the close button so the stars sit centered.
                        const SizedBox(width: 44),
                      ],
                    ),
                    const SizedBox(height: Kids.s8),
                    Mascot(
                      mood: mood,
                      width: 104,
                      operation: session.operation,
                    ),
                    const SizedBox(height: Kids.s4),
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${session.answered + 1} de 10',
                              style: label(size: 13),
                            ),
                            const SizedBox(height: Kids.s8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                question?.prompt ?? '',
                                style: numberStyle(
                                  size: 88,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: Kids.s8),
                    _AnswerBox(text: session.input),
                    const SizedBox(height: Kids.s8),
                    SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: Center(
                        child: AnimatedOpacity(
                          duration: reduce ? Duration.zero : Kids.micro,
                          opacity: isFeedback ? 1 : 0,
                          child: _FeedbackBanner(
                            isCorrect: isCorrect,
                            answer: question?.answer ?? 0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Kids.s8),
                    Expanded(
                      flex: 5,
                      child: _Keypad(
                        enabled: session.phase == Phase.playing,
                        canSubmit: session.canSubmit,
                        onDigit: (digit) {
                          HapticFeedback.selectionClick();
                          notifier.press(digit);
                        },
                        onErase: () {
                          HapticFeedback.selectionClick();
                          notifier.erase();
                        },
                        onSubmit: notifier.submit,
                      ),
                    ),
                  ],
                ),
                // Celebration only, and never when motion is disabled: an
                // instant switch must not burst. Keyed by the answered count
                // so every correct answer replays it.
                if (isFeedback && isCorrect && !reduce)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: Starburst(
                          key: ValueKey(session.answered),
                          size: 320,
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

class _AnswerBox extends StatelessWidget {
  const _AnswerBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final empty = text.isEmpty;
    return SizedBox(
      width: double.infinity,
      height: 72,
      child: Sticker(
        color: Kids.sky,
        radius: Kids.radiusKey,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Kids.s24),
              child: Text(
                empty ? '—' : text,
                style: numberStyle(
                  size: 40,
                  weight: FontWeight.w700,
                  color: empty ? Kids.inkSoft : Kids.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({required this.isCorrect, required this.answer});

  final bool isCorrect;
  final int answer;

  @override
  Widget build(BuildContext context) {
    final color = isCorrect ? Kids.grass : Kids.coral;
    return Sticker(
      color: color,
      radius: Kids.radiusKey,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(Kids.s8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 24,
                color: color,
              ),
              const SizedBox(width: Kids.s8),
              Text(
                isCorrect ? '¡Muy bien!' : 'Era $answer',
                style: numberStyle(
                  size: 24,
                  weight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({
    required this.enabled,
    required this.canSubmit,
    required this.onDigit,
    required this.onErase,
    required this.onSubmit,
  });

  final bool enabled;
  final bool canSubmit;
  final ValueChanged<String> onDigit;
  final VoidCallback onErase;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        for (final row in rows)
          Expanded(
            child: Row(
              children: [
                for (final digit in row)
                  Expanded(
                    child: _Key(
                      onTap: enabled ? () => onDigit(digit) : null,
                      label: digit,
                      child: Text(
                        digit,
                        style: numberStyle(size: 32, weight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _Key(
                  onTap: enabled ? onErase : null,
                  label: 'Borrar',
                  child: const Icon(
                    Icons.backspace_outlined,
                    size: 26,
                    color: Kids.inkSoft,
                  ),
                ),
              ),
              Expanded(
                child: _Key(
                  onTap: enabled ? () => onDigit('0') : null,
                  label: '0',
                  child: Text(
                    '0',
                    style: numberStyle(size: 32, weight: FontWeight.w700),
                  ),
                ),
              ),
              // The only grass key: clearly asleep (40% opacity) until there
              // is something to check.
              Expanded(
                child: _Key(
                  onTap: canSubmit ? onSubmit : null,
                  label: 'Comprobar',
                  background: Kids.grass,
                  borderColor: Kids.grass,
                  child: const Icon(
                    Icons.check_rounded,
                    size: 34,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.child,
    required this.label,
    required this.onTap,
    this.background = Kids.surface,
    this.borderColor = Kids.ink,
  });

  final Widget child;
  final String label;
  final VoidCallback? onTap;
  final Color background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;

    return Padding(
      padding: const EdgeInsets.all(5),
      child: Opacity(
        opacity: disabled ? 0.4 : 1,
        child: PressBounce(
          onTap: onTap,
          label: label,
          child: Sticker(
            color: borderColor,
            background: background,
            radius: Kids.radiusKey,
            child: SizedBox.expand(child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}
