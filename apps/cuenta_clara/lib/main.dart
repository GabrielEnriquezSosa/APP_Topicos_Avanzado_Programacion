import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/session.dart';
import 'presentation/screens/session_screen.dart';
import 'presentation/screens/setup_screen.dart';
import 'presentation/screens/summary_screen.dart';
import 'presentation/state/session_controller.dart';
import 'presentation/theme/grafito.dart';

void main() => runApp(const ProviderScope(child: CuentaClaraApp()));

class CuentaClaraApp extends StatelessWidget {
  const CuentaClaraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cuenta Clara',
      debugShowCheckedModeBanner: false,
      theme: grafitoTheme(),
      home: const _Root(),
    );
  }
}

/// The phase lives in the provider, so navigation is a pure consequence of
/// state. No Navigator routes to keep in sync with the session machine.
class _Root extends ConsumerWidget {
  const _Root();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(sessionProvider.select((s) => s.phase));
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : Grafito.page,
      child: switch (phase) {
        Phase.setup => const SetupScreen(key: ValueKey('setup')),
        Phase.playing ||
        Phase.feedback => const SessionScreen(key: ValueKey('session')),
        Phase.summary => const SummaryScreen(key: ValueKey('summary')),
      },
    );
  }
}
