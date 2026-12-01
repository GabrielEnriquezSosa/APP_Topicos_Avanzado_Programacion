import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuenta_clara/main.dart';

void main() {
  testWidgets('app opens on the cover and the CTA reaches the setup screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: CuentaClaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    // New entry point: the cover, with the crest image and the play CTA.
    expect(find.text('Cuenta Clara'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('¡A jugar!'), findsOneWidget);

    // The mascot's idle float repeats forever, so never pumpAndSettle.
    await tester.tap(find.text('¡A jugar!'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('¿Qué jugamos?'), findsOneWidget);
    expect(find.text('¡Vamos!'), findsOneWidget);
  });
}
