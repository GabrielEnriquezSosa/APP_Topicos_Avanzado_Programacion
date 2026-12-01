import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/kids_theme.dart';
import '../widgets/mascot.dart';
import '../widgets/press_bounce.dart';

/// The cover: the first thing a kid sees. Pure presentation — the session
/// state machine never knows it exists; [onStart] just flips a presentation
/// provider and the normal phase switch takes over.
///
/// Preschool rules again: one giant title, the living mascot, the school
/// crest on a white sticker and a single huge CTA in the thumb zone.
class CoverScreen extends StatelessWidget {
  const CoverScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KidsCanvas(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Kids.s24),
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
                            // Crest and mascot arrive together: fade + rise.
                            const _Entrance(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Mascot(mood: MascotMood.idle, width: 96),
                                  SizedBox(width: Kids.s16),
                                  _Crest(),
                                ],
                              ),
                            ),
                            const SizedBox(height: Kids.s24),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Cuenta Clara',
                                style: numberStyle(
                                  size: 40,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: Kids.s8),
                            Text(
                              'Suma, resta, multiplica y divide jugando',
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: numberStyle(
                                size: 16,
                                weight: FontWeight.w600,
                                color: Kids.inkSoft,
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
                    onStart();
                  },
                  pressedScale: 0.96,
                  label: 'Empezar a jugar',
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
                              '¡A jugar!',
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
                const SizedBox(height: Kids.s12),
                Text(
                  'Tecnológico Nacional de México · Instituto Tecnológico de '
                  'Tuxtepec',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: numberStyle(
                    size: 10.5,
                    weight: FontWeight.w600,
                    color: Kids.inkSoft,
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

/// The official ITTUX crest (D14). Brand rules: never recoloured, cropped,
/// distorted or filtered; always `BoxFit.contain` to keep its aspect ratio;
/// always on a white surface; and the raw image is kept out of the
/// accessibility tree while a real label stands in for it.
class _Crest extends StatelessWidget {
  const _Crest();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Escudo del Instituto Tecnológico de Tuxtepec',
      child: Sticker(
        color: Kids.ink,
        radius: Kids.radiusCard,
        child: SizedBox(
          width: 120,
          height: 120,
          child: Padding(
            padding: const EdgeInsets.all(Kids.s8),
            child: Image.asset(
              'assets/images/logo_ittux.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// Entrance motion for the crest and the mascot: fade in while rising a few
/// pixels. Skipped entirely when the system disables animations.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduce ? 1.0 : 0.0, end: 1.0),
      duration: reduce ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
