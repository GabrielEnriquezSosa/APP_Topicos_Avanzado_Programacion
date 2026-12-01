import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:presente/main.dart';

void main() {
  testWidgets('fresh install shows the seeded roster', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: PresenteApp()));
    await tester.pumpAndSettle();

    expect(find.text('PRESENTE'), findsOneWidget);
    expect(find.text('Ana Ruiz'), findsOneWidget);
    expect(find.text('Marcar presentes'), findsOneWidget);
  });
}
