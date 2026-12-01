import 'package:cuenta_clara/domain/session.dart';
import 'package:cuenta_clara/presentation/screens/cover_screen.dart';
import 'package:cuenta_clara/presentation/screens/session_screen.dart';
import 'package:cuenta_clara/presentation/screens/setup_screen.dart';
import 'package:cuenta_clara/presentation/screens/summary_screen.dart';
import 'package:cuenta_clara/presentation/state/session_controller.dart';
import 'package:cuenta_clara/presentation/theme/kids_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A layout that only works on a wide window is not finished. These tests run
/// every screen on a 390x844 surface (a common Android phone) and again with the
/// system font at 200%: any RenderFlex overflow surfaces as an exception, and
/// the test fails.
const Size _phone = Size(390, 844);

Widget _withTextScale({required Widget child, required double scale}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: kidsTheme(),
    builder: (context, appChild) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: appChild ?? const SizedBox.shrink(),
    ),
    home: child,
  );
}

/// Mirrors the real navigation: the screen is derived from the session phase.
class _Flow extends ConsumerWidget {
  const _Flow({required this.textScale});

  final double textScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(sessionProvider.select((s) => s.phase));
    return _withTextScale(
      scale: textScale,
      child: switch (phase) {
        Phase.setup => const SetupScreen(),
        Phase.playing || Phase.feedback => const SessionScreen(),
        Phase.summary => const SummaryScreen(),
      },
    );
  }
}

/// The mascot's idle float repeats forever, so pumpAndSettle would never
/// settle: we advance a bounded amount of time instead.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 240));
  await tester.pump(const Duration(milliseconds: 700));
}

Future<void> _pump(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = Size(_phone.width * 3, _phone.height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(app);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('configuracion cabe en telefono a escala $scale', (
      tester,
    ) async {
      await _pump(tester, ProviderScope(child: _Flow(textScale: scale)));
      expect(tester.takeException(), isNull);
      expect(find.text('¡Vamos!'), findsWidgets);
    });

    testWidgets('portada cabe en telefono a escala $scale', (tester) async {
      await _pump(
        tester,
        _withTextScale(
          scale: scale,
          child: CoverScreen(onStart: () {}),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('¡A jugar!'), findsOneWidget);
    });

    testWidgets('resumen cabe en telefono a escala $scale', (tester) async {
      await _pump(
        tester,
        ProviderScope(
          child: _withTextScale(scale: scale, child: const SummaryScreen()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Otra vez'), findsOneWidget);
    });
  }

  testWidgets('la sesion arranca, pinta el teclado y acepta un digito', (
    tester,
  ) async {
    await _pump(tester, const ProviderScope(child: _Flow(textScale: 1)));

    await tester.tap(find.text('¡Vamos!'));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('7'), findsOneWidget);

    await tester.tap(find.text('7'));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Leaving the session must cancel the advance timer.
    await tester.tap(find.byIcon(Icons.close_rounded));
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la sesion cabe a escala 2 tras arrancar', (tester) async {
    await _pump(tester, const ProviderScope(child: _Flow(textScale: 2)));

    await tester.tap(find.text('¡Vamos!'));
    await _settle(tester);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await _settle(tester);
  });
}
