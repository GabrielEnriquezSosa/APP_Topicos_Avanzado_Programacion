import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/intro_provider.dart';
import '../theme/campus_theme.dart';

/// The institutional cover, laid out like a document rather than a splash:
/// SEP/TecNM eyebrow, the official ITTUX crest on white, the serif wordmark
/// and the single way in. Pure presentation state: the CTA only flips
/// [showIntroProvider]; nothing here touches the domain, the persistence or
/// the attendance cycle.
class CoverScreen extends ConsumerWidget {
  const CoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instant = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: Campus.paper,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: _Entrance(
                  instant: instant,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Campus.s24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const _OfficialCrest(),
                        const SizedBox(height: Campus.s24),
                        Text(
                          'S.E.P. · TECNOLÓGICO NACIONAL DE MÉXICO',
                          textAlign: TextAlign.center,
                          style: label().copyWith(fontSize: 9),
                        ),
                        const SizedBox(height: Campus.s8),
                        Text('PRESENTE', style: displayStyle(size: 44)),
                        const SizedBox(height: Campus.s8),
                        Text(
                          'Registro de asistencia',
                          style: dataStyle(size: 15, color: Campus.inkSoft),
                        ),
                        const SizedBox(height: Campus.s16),
                        Container(width: 48, height: 1, color: Campus.brass),
                        const SizedBox(height: Campus.s16),
                        Text(
                          'INSTITUTO TECNOLÓGICO DE TUXTEPEC',
                          textAlign: TextAlign.center,
                          style: label().copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: Campus.s32),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            onPressed: () =>
                                ref.read(showIntroProvider.notifier).state =
                                    false,
                            style: FilledButton.styleFrom(
                              backgroundColor: Campus.burgundy,
                              foregroundColor: Campus.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  Campus.radiusCard,
                                ),
                              ),
                              textStyle: const TextStyle(
                                fontFamily: Campus.sans,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Text('Comenzar'),
                          ),
                        ),
                        const SizedBox(height: Campus.s24),
                        Text(
                          'Sistemas y Computación',
                          style: TextStyle(
                            fontFamily: Campus.sans,
                            fontSize: 10.5,
                            color: Campus.inkSoft,
                          ),
                        ),
                      ],
                    ),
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

/// The official circular crest of the Instituto Tecnológico de Tuxtepec, on a
/// white surface. Brand rules: never recolored, cropped, distorted or faded —
/// `BoxFit.contain` keeps the aspect ratio, and `excludeFromSemantics` keeps
/// the raw image out of the accessibility tree while the outer Semantics
/// carries the real label instead.
class _OfficialCrest extends StatelessWidget {
  const _OfficialCrest();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Escudo del Instituto Tecnológico de Tuxtepec',
      child: Container(
        width: 112,
        height: 112,
        padding: const EdgeInsets.all(Campus.s8),
        decoration: BoxDecoration(
          color: Campus.surface,
          borderRadius: BorderRadius.circular(Campus.radiusCard),
          border: Border.all(color: Campus.rule),
        ),
        child: Image.asset(
          'assets/images/logo_ittux.png',
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// One fade + 6px rise over 220ms, played once. When the system disables
/// animations everything is instant; nothing loops.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.instant, required this.child});

  final bool instant;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: instant ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 6 * (1 - t)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
