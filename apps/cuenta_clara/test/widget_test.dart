import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuenta_clara/domain/session.dart';
import 'package:cuenta_clara/main.dart';
import 'package:cuenta_clara/presentation/widgets/mascot.dart';

void main() {
  testWidgets('app opens on the cover and the CTA reaches the setup screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CuentaClaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    // New entry point: the cover, with the crest image and the play CTA.
    expect(find.text('Matik'), findsOneWidget);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Matik');
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('¡A jugar!'), findsOneWidget);

    // The mascot's idle float repeats forever, so never pumpAndSettle.
    await tester.tap(find.text('¡A jugar!'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('¿Qué jugamos?'), findsOneWidget);
    expect(find.text('¡Vamos!'), findsOneWidget);
  });

  testWidgets('la mascota de la sesión muestra la operación elegida', (
    WidgetTester tester,
  ) async {
    // Same 390x844 surface the layout tests use: on the default 800x600 window
    // the operation cards sit below the fold and can never be tapped.
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: CuentaClaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('¡A jugar!'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 700));

    // The mascot's glyph has to match the operation the child picked, or the
    // character ends up showing a symbol the round is not about.
    await tester.tap(find.text('Multiplicar'));
    await tester.pump();
    await tester.tap(find.text('¡Vamos!'));
    await tester.pump(const Duration(milliseconds: 300));

    final mascot = tester.widget<Mascot>(find.byType(Mascot));
    expect(mascot.operation, Operation.multiply);
  });
}
