import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:presente/domain/roster_repository.dart';
import 'package:presente/domain/student.dart';
import 'package:presente/presentation/screens/attendance_screen.dart';
import 'package:presente/presentation/screens/cover_screen.dart';
import 'package:presente/presentation/state/attendance_controller.dart';
import 'package:presente/presentation/theme/campus_theme.dart';

/// A layout that only works on a wide window is not finished. These tests run
/// the screen on a 390x844 surface (a common Android phone) and again with the
/// system font at 200%: any RenderFlex overflow surfaces as an exception and
/// fails the test.
const Size _phone = Size(390, 844);

class _FakeRosterRepository implements RosterRepository {
  _FakeRosterRepository(this.students);

  List<Student> students;

  @override
  Future<List<Student>> load() async => students;

  @override
  Future<void> save(List<Student> value) async => students = value;
}

List<Student> _roster() => [
  for (var i = 0; i < 12; i++)
    Student(id: 's$i', name: 'Alumno Número ${i + 1} Apellido Compuesto'),
];

Widget _app({required List<Student> roster, required double scale}) {
  return ProviderScope(
    overrides: [
      rosterRepositoryProvider.overrideWithValue(_FakeRosterRepository(roster)),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: campusTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child ?? const SizedBox.shrink(),
      ),
      home: const AttendanceScreen(),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required List<Student> roster,
  required double scale,
}) async {
  tester.view.physicalSize = Size(_phone.width * 3, _phone.height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_app(roster: roster, scale: scale));
  await tester.pumpAndSettle();
}

void main() {
  // The cover must hold the institutional document together on a phone and at
  // 200% system font, where the copy wraps instead of overflowing.
  for (final scale in [1.0, 2.0]) {
    testWidgets('la portada cabe a escala $scale', (tester) async {
      tester.view.physicalSize = Size(_phone.width * 3, _phone.height * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: campusTheme(),
            home: const CoverScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('PRESENTE'), findsOneWidget);
      expect(find.text('Comenzar'), findsOneWidget);
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('lista de 12 alumnos cabe a escala $scale', (tester) async {
      await _pump(tester, roster: _roster(), scale: scale);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Alumno Número 1'), findsOneWidget);
    });

    testWidgets('estado vacio cabe a escala $scale', (tester) async {
      await _pump(tester, roster: const [], scale: scale);
      expect(tester.takeException(), isNull);
      expect(find.text('La lista está vacía'), findsOneWidget);
    });
  }

  testWidgets(
    'el masthead navy, el resumen superpuesto y la lista componen la pantalla',
    (tester) async {
      await _pump(tester, roster: _roster(), scale: 1.0);
      expect(tester.takeException(), isNull);

      // Navy masthead copy.
      expect(find.text('REGISTRO DE ASISTENCIA'), findsOneWidget);
      expect(find.text('PRESENTE'), findsOneWidget);
      // Overlapping summary card: the ring fraction and the marked line.
      expect(find.text('0/12'), findsOneWidget);
      expect(find.text('0 de 12 marcados'), findsOneWidget);
      // Section header above the roster.
      expect(find.text('LISTA'), findsOneWidget);
      expect(find.text('12 alumnos'), findsOneWidget);
    },
  );

  testWidgets('un toque cambia el estado y actualiza el resumen derivado', (
    tester,
  ) async {
    await _pump(tester, roster: _roster(), scale: 1.0);
    expect(tester.takeException(), isNull);

    // Everyone starts absent.
    expect(find.text('Presente'), findsNothing);

    await tester.tap(find.textContaining('Alumno Número 1'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Presente'), findsOneWidget);
    expect(find.text('1 de 12 marcados'), findsOneWidget);
  });

  testWidgets('borrar con deslizamiento deja deshacer y no rompe el layout', (
    tester,
  ) async {
    await _pump(tester, roster: _roster(), scale: 1.0);

    await tester.drag(
      find.textContaining('Alumno Número 1'),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Deshacer'), findsOneWidget);
  });
}
