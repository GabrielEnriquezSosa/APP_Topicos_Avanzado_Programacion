import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/grafito.dart';
import '../../domain/session.dart';
import '../state/session_controller.dart';

/// Screen 3 of 3: the wrap-up.
///
/// Microcopy is part of the interface: the headline reacts to performance
/// instead of shouting "¡Felicidades!" no matter what happened.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final notifier = ref.read(sessionProvider.notifier);
    final accuracy = (session.accuracy * 100).round();
    final headline = accuracy >= 90
        ? 'Impecable.'
        : accuracy >= 70
        ? 'Buen trabajo.'
        : 'Sigue practicando.';

    return Scaffold(
      body: Stack(
        children: [
          const GrafitoGlow(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Grafito.s24,
                Grafito.s16,
                Grafito.s24,
                Grafito.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SESIÓN TERMINADA', style: overline()),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: Grafito.s24),
                          Text(
                            headline,
                            style: TextStyle(
                              fontSize: 32,
                              height: 1.15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.9,
                              color: Grafito.ink,
                            ),
                          ),
                          const SizedBox(height: Grafito.s24),
                          // The score is the loudest element on screen, so it
                          // scales down instead of overflowing when the system
                          // font is huge.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '${session.correct}',
                                  style: monoText(
                                    size: 76,
                                    weight: FontWeight.w700,
                                    color: Grafito.accent,
                                    letterSpacing: -3,
                                  ),
                                ),
                                const SizedBox(width: Grafito.s8),
                                Text(
                                  '/ ${SessionState.totalQuestions}',
                                  style: monoText(
                                    size: 24,
                                    color: Grafito.inkFaint,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Grafito.s16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: session.accuracy,
                              minHeight: 6,
                              backgroundColor: Grafito.border,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Grafito.accent,
                              ),
                            ),
                          ),
                          const SizedBox(height: Grafito.s8),
                          Text(
                            'Precisión $accuracy%',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Grafito.inkMuted,
                            ),
                          ),
                          const SizedBox(height: Grafito.s24),
                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  label: 'MEJOR RACHA',
                                  value: '${session.bestStreak}',
                                  color: Grafito.violet,
                                ),
                              ),
                              const SizedBox(width: Grafito.s12),
                              Expanded(
                                child: _StatCard(
                                  label: 'ERRORES',
                                  value: '${session.wrong}',
                                  color: Grafito.danger,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: Grafito.s24),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 15,
                                color: Grafito.inkFaint,
                              ),
                              const SizedBox(width: Grafito.s8),
                              Expanded(
                                child: Text(
                                  'Las respuestas incorrectas se quedan más tiempo en pantalla a propósito.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    height: 1.4,
                                    color: Grafito.inkFaint,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 56,
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        HapticFeedback.mediumImpact();
                        notifier.start();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Grafito.accent,
                        foregroundColor: Grafito.accentInk,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            Grafito.radiusKey,
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontFamily: Grafito.sans,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('Otra vez'),
                    ),
                  ),
                  const SizedBox(height: Grafito.s12),
                  SizedBox(
                    height: 52,
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: notifier.backToSetup,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Grafito.ink,
                        side: const BorderSide(color: Grafito.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            Grafito.radiusKey,
                          ),
                        ),
                        textStyle: const TextStyle(
                          fontFamily: Grafito.sans,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Cambiar modo'),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Grafito.s16),
      decoration: BoxDecoration(
        color: Grafito.surface,
        borderRadius: BorderRadius.circular(Grafito.radiusCard),
        border: Border.all(color: Grafito.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: overline()),
          const SizedBox(height: Grafito.s8),
          Text(
            value,
            style: monoText(
              size: 30,
              weight: FontWeight.w700,
              color: color,
              letterSpacing: -1.2,
            ),
          ),
        ],
      ),
    );
  }
}
