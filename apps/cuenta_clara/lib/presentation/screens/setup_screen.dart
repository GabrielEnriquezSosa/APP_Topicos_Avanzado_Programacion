import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/grafito.dart';
import '../../domain/session.dart';
import '../state/session_controller.dart';

/// Screen 1 of 3: configure the session.
///
/// The primary action is pinned to the bottom (thumb zone) while the content
/// scrolls, so a small phone or a large system font never pushes the CTA out of
/// reach and never overflows.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operation = ref.watch(sessionProvider.select((s) => s.operation));
    final difficulty = ref.watch(sessionProvider.select((s) => s.difficulty));
    final notifier = ref.read(sessionProvider.notifier);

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
                  const _Brand(),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: Grafito.s32),
                              Text(
                                '¿Qué entrenamos\nhoy?',
                                style: TextStyle(
                                  fontSize: 34,
                                  height: 1.12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1,
                                  color: Grafito.ink,
                                ),
                              ),
                              const SizedBox(height: Grafito.s8),
                              Text(
                                '10 preguntas. Sin reloj, sin castigos.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Grafito.inkMuted,
                                ),
                              ),
                              const SizedBox(height: Grafito.s32),
                              Text('OPERACIÓN', style: overline()),
                              const SizedBox(height: Grafito.s12),
                              GridView.count(
                                crossAxisCount: 2,
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                physics: const NeverScrollableScrollPhysics(),
                                childAspectRatio: 1.9,
                                mainAxisSpacing: Grafito.s12,
                                crossAxisSpacing: Grafito.s12,
                                children: [
                                  for (final op in Operation.values)
                                    _OperationTile(
                                      operation: op,
                                      selected: op == operation,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        notifier.selectOperation(op);
                                      },
                                    ),
                                ],
                              ),
                              const SizedBox(height: Grafito.s24),
                              Text('DIFICULTAD', style: overline()),
                              const SizedBox(height: Grafito.s12),
                              Row(
                                children: [
                                  for (final level in Difficulty.values) ...[
                                    Expanded(
                                      child: _DifficultyPill(
                                        difficulty: level,
                                        selected: level == difficulty,
                                        onTap: () {
                                          HapticFeedback.selectionClick();
                                          notifier.selectDifficulty(level);
                                        },
                                      ),
                                    ),
                                    if (level != Difficulty.values.last)
                                      const SizedBox(width: Grafito.s12),
                                  ],
                                ],
                              ),
                              const SizedBox(height: Grafito.s24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 58,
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
                          letterSpacing: 0.1,
                        ),
                      ),
                      child: const Text('Empezar sesión'),
                    ),
                  ),
                  const SizedBox(height: Grafito.s12),
                  Center(
                    child: Text(
                      'Sin internet · sin cuentas · sin distractores',
                      style: TextStyle(
                        fontSize: 11,
                        color: Grafito.inkFaint,
                        letterSpacing: 0.2,
                      ),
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

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Grafito.accent,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: Grafito.s8),
        Text(
          'CUENTA CLARA',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
            color: Grafito.inkMuted,
          ),
        ),
      ],
    );
  }
}

class _OperationTile extends StatelessWidget {
  const _OperationTile({
    required this.operation,
    required this.selected,
    required this.onTap,
  });

  final Operation operation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = selected ? Grafito.accent : Grafito.border;
    return Semantics(
      button: true,
      selected: selected,
      label: operation.label,
      child: Material(
        color: selected
            ? Grafito.accent.withValues(alpha: 0.08)
            : Grafito.surface,
        borderRadius: BorderRadius.circular(Grafito.radiusCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Grafito.radiusCard),
          child: AnimatedContainer(
            duration: Grafito.quick,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Grafito.radiusCard),
              border: Border.all(color: accent, width: selected ? 1.5 : 1),
            ),
            padding: const EdgeInsets.all(Grafito.s12),
            child: Row(
              children: [
                Text(
                  operation.symbol,
                  style: monoText(
                    size: 30,
                    weight: FontWeight.w700,
                    color: selected ? Grafito.accent : Grafito.ink,
                  ),
                ),
                const SizedBox(width: Grafito.s12),
                Expanded(
                  child: Text(
                    operation.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: selected ? Grafito.ink : Grafito.inkMuted,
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

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: difficulty.label,
      child: Material(
        color: selected
            ? Grafito.accent.withValues(alpha: 0.08)
            : Grafito.surface,
        borderRadius: BorderRadius.circular(Grafito.radiusKey),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Grafito.radiusKey),
          child: AnimatedContainer(
            duration: Grafito.quick,
            // No fixed height: the pill must grow with the system font instead of
            // clipping it. Two 14/11 labels fit in 56 at 100%, not at 200%.
            padding: const EdgeInsets.symmetric(
              horizontal: Grafito.s16,
              vertical: Grafito.s12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Grafito.radiusKey),
              border: Border.all(
                color: selected ? Grafito.accent : Grafito.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        difficulty.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: selected ? Grafito.ink : Grafito.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        difficulty.hint,
                        style: TextStyle(fontSize: 11, color: Grafito.inkFaint),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: Grafito.accent,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
