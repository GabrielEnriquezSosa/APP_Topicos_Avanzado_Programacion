import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:presente/main.dart';

void main() {
  testWidgets(
    'la portada institucional abre la app y Comenzar lleva a la lista',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const ProviderScope(child: PresenteApp()));
      await tester.pumpAndSettle();

      // The entry screen is the cover: eyebrow, wordmark, official crest,
      // group preview card, and CTA.
      expect(
        find.text('S.E.P. · TECNOLÓGICO NACIONAL DE MÉXICO'),
        findsOneWidget,
      );
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
        'Asistec',
      );
      expect(find.text('ASISTEC'), findsOneWidget);
      expect(
        find.text('Ing. en Sistemas Computacionales (ISC)'),
        findsOneWidget,
      );
      expect(
        find.text('ISC · 3er semestre · 12 alumnos en lista'),
        findsOneWidget,
      );
      expect(find.text('Iniciar pase de lista'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // The attendance screen is not reachable until the CTA is tapped.
      expect(find.text('Ana Ruiz'), findsNothing);

      await tester.tap(find.text('Iniciar pase de lista'));
      await tester.pumpAndSettle();

      // Now the attendance screen with the seeded roster takes over in dark
      // mode by default (Aula Nocturna).
      expect(find.text('Iniciar pase de lista'), findsNothing);
      expect(find.text('Ana Ruiz'), findsOneWidget);
      expect(find.text('ISC · 3er semestre'), findsOneWidget);
      expect(find.byTooltip('Cambiar a modo claro'), findsOneWidget);
      expect(find.text('Todos presentes'), findsOneWidget);
      expect(find.text('Reiniciar'), findsOneWidget);
    },
  );

  testWidgets('la hoja de alta valida el nombre y agrega al alumno', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: PresenteApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Iniciar pase de lista'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Agregar alumno'));
    await tester.pumpAndSettle();
    expect(find.text('NOMBRE Y APELLIDO'), findsOneWidget);
    expect(find.text('Cancelar'), findsOneWidget);

    // Submitting an empty name must not close the sheet: it reports the error
    // in place instead of scolding while the teacher is still typing.
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un nombre'), findsOneWidget);
    expect(find.text('NOMBRE Y APELLIDO'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Mariana Cortés');
    await tester.tap(find.text('Agregar'));
    await tester.pumpAndSettle();

    // The sheet is gone and the new, still unmarked student is in the roster.
    expect(find.text('NOMBRE Y APELLIDO'), findsNothing);
    expect(find.text('Mariana Cortés'), findsOneWidget);
    expect(find.text('Deshacer'), findsOneWidget);
  });

  testWidgets('el tema claro y oscuro persiste al reiniciar la app', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: PresenteApp()));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('ASISTEC'))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('Iniciar pase de lista'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cambiar a modo claro'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cambiar a modo oscuro'), findsOneWidget);

    // Simulate closing and reopening the app with a fresh ProviderScope.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(const ProviderScope(child: PresenteApp()));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('ASISTEC'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.text('Iniciar pase de lista'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cambiar a modo oscuro'), findsOneWidget);

    // Toggle back to dark mode and verify persistence across another restart.
    await tester.tap(find.byTooltip('Cambiar a modo oscuro'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cambiar a modo claro'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(const ProviderScope(child: PresenteApp()));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.text('ASISTEC'))).brightness,
      Brightness.dark,
    );
  });
}
