import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/grafito.dart';
import '../../domain/session.dart';
import '../state/session_controller.dart';

/// Screen 2 of 3: the session loop.
///
/// Three deliberate decisions live here:
/// 1. The keypad is ours, not the system one: digits stay in the thumb zone and
///    the grid never shifts the layout.
/// 2. Feedback uses four channels at once (color, icon, text, haptics) so it is
///    never color-only.
/// 3. The feedback slot keeps its height when empty, so answering never makes
///    the question jump.
class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final notifier = ref.read(sessionProvider.notifier);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isFeedback = session.phase == Phase.feedback;
    final isCorrect = session.lastWasCorrect;
    final question = session.question;

    return Scaffold(
      body: Stack(
        children: [
          GrafitoGlow(
            color: !isFeedback
                ? Grafito.accent
                : (isCorrect ? Grafito.success : Grafito.danger),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Grafito.s16,
                Grafito.s8,
                Grafito.s16,
                Grafito.s16,
              ),
              child: Column(
                children: [
                  _TopBar(session: session, onClose: notifier.backToSetup),
                  Expanded(
                    flex: 3,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'PREGUNTA ${session.answered + 1} DE ${SessionState.totalQuestions}',
                            style: overline(),
                          ),
                          const SizedBox(height: Grafito.s12),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              question?.prompt ?? '',
                              style: monoText(
                                size: 58,
                                weight: FontWeight.w700,
                                letterSpacing: -2.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: Grafito.s16),
                          _InputBox(text: session.input),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: AnimatedOpacity(
                      duration: reduceMotion ? Duration.zero : Grafito.quick,
                      opacity: isFeedback ? 1 : 0,
                      child: _FeedbackBanner(
                        isCorrect: isCorrect,
                        answer: question?.answer ?? 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: Grafito.s12),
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
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.session, required this.onClose});

  final SessionState session;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Salir de la sesión',
          child: Material(
            color: Grafito.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onClose,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Grafito.border),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: Grafito.inkMuted,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: Grafito.s12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: session.progress,
              minHeight: 6,
              backgroundColor: Grafito.border,
              valueColor: const AlwaysStoppedAnimation<Color>(Grafito.accent),
            ),
          ),
        ),
        const SizedBox(width: Grafito.s12),
        _StreakChip(streak: session.streak),
      ],
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    final lit = streak > 0;
    final color = lit ? Grafito.violet : Grafito.inkFaint;
    return Semantics(
      label: 'Racha de $streak respuestas correctas seguidas',
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: Grafito.s12),
        decoration: BoxDecoration(
          color: lit ? Grafito.violet.withValues(alpha: 0.10) : Grafito.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: lit
                ? Grafito.violet.withValues(alpha: 0.35)
                : Grafito.border,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.bolt_rounded, size: 16, color: color),
            const SizedBox(width: 4),
            Text('$streak', style: monoText(size: 14, color: color)),
          ],
        ),
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final empty = text.isEmpty;
    return AnimatedContainer(
      duration: Grafito.quick,
      height: 62,
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: Grafito.s24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Grafito.surface,
        borderRadius: BorderRadius.circular(Grafito.radiusCard),
        border: Border.all(
          color: empty ? Grafito.border : Grafito.borderStrong,
        ),
      ),
      child: Text(
        empty ? '—' : text,
        style: monoText(
          size: 32,
          weight: FontWeight.w600,
          color: empty ? Grafito.inkFaint : Grafito.ink,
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
    final color = isCorrect ? Grafito.success : Grafito.danger;
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: Grafito.s8),
          Text(
            isCorrect ? '¡Correcto!' : 'Era $answer',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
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
                  icon: Icons.backspace_outlined,
                  iconColor: Grafito.inkMuted,
                ),
              ),
              Expanded(
                child: _Key(
                  onTap: enabled ? () => onDigit('0') : null,
                  label: '0',
                ),
              ),
              Expanded(
                child: _Key(
                  onTap: canSubmit ? onSubmit : null,
                  icon: Icons.check_rounded,
                  filled: true,
                  iconColor: Grafito.accentInk,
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
    required this.onTap,
    this.label,
    this.icon,
    this.filled = false,
    this.iconColor = Grafito.ink,
  });

  final VoidCallback? onTap;
  final String? label;
  final IconData? icon;
  final bool filled;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final background = filled ? Grafito.accent : Grafito.raised;
    final borderColor = filled ? Grafito.accent : Grafito.border;
    final contentColor = filled ? Grafito.accentInk : Grafito.ink;

    return Padding(
      padding: const EdgeInsets.all(5),
      child: Opacity(
        opacity: disabled ? 0.35 : 1,
        child: Semantics(
          button: true,
          enabled: !disabled,
          label:
              label ??
              (icon == Icons.backspace_outlined ? 'Borrar' : 'Comprobar'),
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(Grafito.radiusKey),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(Grafito.radiusKey),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Grafito.radiusKey),
                  border: Border.all(color: borderColor),
                ),
                child: icon != null
                    ? Icon(
                        icon,
                        size: 24,
                        color: filled ? iconColor : iconColor,
                      )
                    : Text(
                        label ?? '',
                        style: monoText(
                          size: 26,
                          weight: FontWeight.w600,
                          color: contentColor,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
