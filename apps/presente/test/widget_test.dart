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

      // The entry screen is the cover: eyebrow, wordmark, official crest and CTA.
      expect(
        find.text('S.E.P. · TECNOLÓGICO NACIONAL DE MÉXICO'),
        findsOneWidget,
      );
      expect(find.text('PRESENTE'), findsOneWidget);
      expect(find.text('Comenzar'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // The attendance screen is not reachable until the CTA is tapped.
      expect(find.text('Ana Ruiz'), findsNothing);

      await tester.tap(find.text('Comenzar'));
      await tester.pumpAndSettle();

      // Now the attendance screen with the seeded roster takes over.
      expect(find.text('Comenzar'), findsNothing);
      expect(find.text('Ana Ruiz'), findsOneWidget);
      expect(find.text('Marcar presentes'), findsOneWidget);
    },
  );
}
