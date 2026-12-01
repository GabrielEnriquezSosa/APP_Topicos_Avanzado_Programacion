import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/session.dart';
import '../state/session_controller.dart';
import '../theme/kids_theme.dart';
import '../widgets/press_bounce.dart';

/// Screen 1 of 3: choose what to play.
///
/// Preschool rules: no sentences, huge targets, one decision per card. The
/// primary action stays pinned to the bottom (thumb zone) while the content
/// scrolls, so a small phone or a huge system font never pushes it out of
/// reach. Kid-facing copy is mapped here; the domain keeps its own labels.
const _operationLabels = <Operation, String>{
  Operation.add: 'Sumar',
  Operation.subtract: 'Restar',
  Operation.multiply: 'Multiplicar',
  Operation.divide: 'Dividir',
};

const _operationColors = <Operation, Color>{
  Operation.add: Kids.sun,
  Operation.subtract: Kids.coral,
  Operation.multiply: Kids.grass,
  Operation.divide: Kids.grape,
};

const _difficultyLabels = <Difficulty, String>{
  Difficulty.easy: 'Fácil',
  Difficulty.medium: 'Más grande',
};

class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final operation = ref.watch(sessionProvider.select((s) => s.operation));
    final difficulty = ref.watch(sessionProvider.select((s) => s.difficulty));
    final notifier = ref.read(sessionProvider.notifier);

    return Scaffold(
      body: KidsCanvas(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Kids.s24,
              vertical: Kids.s16,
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
                            const SizedBox(height: Kids.s16),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '¿Qué jugamos?',
                                style: numberStyle(
                                  size: 40,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: Kids.s24),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: 1.2,
                              mainAxisSpacing: Kids.s12,
                              crossAxisSpacing: Kids.s12,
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
                            const SizedBox(height: Kids.s24),
                            Row(
                              children: [
                                for (final level in Difficulty.values) ...[
                                  if (level != Difficulty.values.first)
                                    const SizedBox(width: Kids.s12),
                                  Expanded(
                                    child: _DifficultyOption(
                                      difficulty: level,
                                      selected: level == difficulty,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        notifier.selectDifficulty(level);
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: Kids.s24),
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
                  label: 'Empezar la partida',
                  child: Sticker(
                    color: Kids.coral,
                    background: Kids.coral,
                    radius: Kids.radiusPill,
                    child: SizedBox(
                      height: 76,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Kids.s24,
                            ),
                            child: Text(
                              '¡Vamos!',
                              style: numberStyle(
                                size: 30,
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
              ],
            ),
          ),
        ),
      ),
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
    final accent = _operationColors[operation]!;
    return PressBounce(
      onTap: onTap,
      pressedScale: 0.96,
      label: 'Elegir ${_operationLabels[operation]}',
      child: Sticker(
        color: selected ? accent : Kids.ink,
        // Selected fills the card with the accent: accent text on white fails
        // contrast for sun and sky. Ink on a saturated sticker is ~9:1 and a
        // child still reads the filled card as "this one is chosen".
        background: selected ? accent : Kids.surface,
        radius: Kids.radiusCard,
        child: Padding(
          padding: const EdgeInsets.all(Kids.s12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    operation.symbol,
                    style: numberStyle(
                      size: 56,
                      weight: FontWeight.w800,
                      color: Kids.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Kids.s4),
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _operationLabels[operation]!,
                    style: numberStyle(
                      size: 20,
                      weight: FontWeight.w700,
                      color: selected ? Kids.ink : Kids.inkSoft,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyOption extends StatelessWidget {
  const _DifficultyOption({
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressBounce(
      onTap: onTap,
      pressedScale: 0.96,
      label: 'Elegir ${_difficultyLabels[difficulty]}',
      child: Sticker(
        color: selected ? Kids.sky : Kids.ink,
        background: selected ? Kids.sky : Kids.surface,
        radius: Kids.radiusPill,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Kids.s12,
            vertical: Kids.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _difficultyLabels[difficulty]!,
                style: numberStyle(
                  size: 24,
                  weight: FontWeight.w800,
                  color: Kids.ink,
                ),
              ),
              const SizedBox(height: Kids.s4),
              Text(
                difficulty.hint,
                style: numberStyle(
                  size: 14,
                  weight: FontWeight.w600,
                  // On the filled option the muted grey drops to ~3:1 against the
                  // accent, so the selected state uses ink like the title.
                  color: selected ? Kids.ink : Kids.inkSoft,
                ),
              ),
              const SizedBox(height: Kids.s4),
              // Fixed slot: the check appears without shifting the option.
              SizedBox(
                height: 22,
                child: selected
                    ? const Icon(Icons.check_rounded, size: 22, color: Kids.ink)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
