import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuenta_clara/main.dart';

void main() {
  testWidgets('app renders the setup screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CuentaClaraApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('¿Qué jugamos?'), findsOneWidget);
    expect(find.text('¡Vamos!'), findsOneWidget);
  });
}
