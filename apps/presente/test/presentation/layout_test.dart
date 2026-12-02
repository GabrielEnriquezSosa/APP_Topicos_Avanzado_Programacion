import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:presente/domain/roster_repository.dart';
import 'package:presente/domain/student.dart';
import 'package:presente/presentation/screens/attendance_screen.dart';
import 'package:presente/presentation/screens/cover_screen.dart';
import 'package:presente/presentation/state/attendance_controller.dart';
import 'package:presente/presentation/state/intro_provider.dart';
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

List<Student> _realisticRoster() => const [
  Student(id: 'a1', name: 'Ana Ruiz'),
  Student(id: 'a2', name: 'Bruno Salas'),
  Student(id: 'a3', name: 'Carla Méndez'),
  Student(id: 'a4', name: 'Diego Ortiz'),
  Student(id: 'a5', name: 'Elena Vargas'),
  Student(id: 'a6', name: 'Fabián Cruz'),
  Student(id: 'a7', name: 'Gabriela Ríos'),
  Student(id: 'a8', name: 'Hugo Navarro'),
  Student(id: 'a9', name: 'Itzel Ramos'),
  Student(id: 'a10', name: 'Javier Peña'),
  Student(id: 'a11', name: 'Karla Domínguez'),
  Student(id: 'a12', name: 'Luis Beltrán'),
];

Widget _app({
  required List<Student> roster,
  required double scale,
  Widget home = const AttendanceScreen(),
}) {
  return ProviderScope(
    overrides: [
      rosterRepositoryProvider.overrideWithValue(_FakeRosterRepository(roster)),
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final themeMode = ref.watch(themeModeProvider);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: campusTheme(brightness: Brightness.light),
          darkTheme: campusTheme(brightness: Brightness.dark),
          themeMode: themeMode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child ?? const SizedBox.shrink(),
          ),
          home: home,
        );
      },
    ),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required List<Student> roster,
  required double scale,
  Widget home = const AttendanceScreen(),
}) async {
  tester.view.physicalSize = Size(_phone.width * 3, _phone.height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_app(roster: roster, scale: scale, home: home));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // The cover must hold together on a phone and at 200% system font, where the
  // copy wraps instead of overflowing.
  for (final scale in [1.0, 2.0]) {
    testWidgets('la portada Aula Nocturna cabe a escala $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        roster: _roster(),
        scale: scale,
        home: const CoverScreen(),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('ASISTEC'), findsOneWidget);
      expect(find.text('Iniciar pase de lista'), findsOneWidget);
      expect(
        find.text('ISC · 3er semestre · 12 alumnos en lista'),
        findsOneWidget,
      );
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('cuadricula de 12 alumnos cabe a escala $scale', (
      tester,
    ) async {
      await _pump(tester, roster: _roster(), scale: scale);
      expect(tester.takeException(), isNull);
      expect(find.text('Alumno Número 1 Apellido Compuesto'), findsOneWidget);
    });

    testWidgets('estado vacio cabe a escala $scale', (tester) async {
      await _pump(tester, roster: const [], scale: scale);
      expect(tester.takeException(), isNull);
      expect(find.text('La lista está vacía'), findsOneWidget);
    });
  }

  testWidgets(
    'los 12 alumnos del grupo caben en cuadricula de 2 columnas sin scroll a 1.0x',
    (tester) async {
      await _pump(tester, roster: _realisticRoster(), scale: 1.0);
      expect(tester.takeException(), isNull);

      expect(find.text('Ana Ruiz'), findsOneWidget);
      expect(find.text('Luis Beltrán'), findsOneWidget);

      final dockTop = tester.getTopLeft(find.text('Todos presentes')).dy;
      final lastCardBottom = tester.getBottomLeft(find.text('Luis Beltrán')).dy;
      expect(lastCardBottom, lessThan(dockTop));
    },
  );

  testWidgets(
    'encabezado Aula Nocturna, telemetria y controles componen la vista',
    (tester) async {
      await _pump(tester, roster: _roster(), scale: 1.0);
      expect(tester.takeException(), isNull);

      expect(find.text('Asistec'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('ASISTENCIA'), findsOneWidget);
      expect(find.text('presentes'), findsOneWidget);
      expect(find.text('ISC · 3er semestre'), findsOneWidget);
      expect(find.text('Lista'), findsOneWidget);
      expect(find.text('Todos presentes'), findsOneWidget);
      expect(find.text('Reiniciar'), findsOneWidget);
      expect(find.byTooltip('Cambiar a modo claro'), findsOneWidget);
    },
  );

  testWidgets('un toque cambia el estado y actualiza telemetria en vivo', (
    tester,
  ) async {
    await _pump(tester, roster: _roster(), scale: 1.0);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Alumno Número 1 Apellido Compuesto'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('8%'), findsOneWidget);

    await tester.tap(find.text('Todos presentes'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Deshacer'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.text('8%'), findsOneWidget);
  });

  testWidgets('alternar modo claro y vista de lista funciona sin overflow', (
    tester,
  ) async {
    await _pump(tester, roster: _roster(), scale: 1.0);

    await tester.tap(find.byTooltip('Cambiar a modo claro'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Cambiar a modo oscuro'), findsOneWidget);

    await tester.tap(find.text('Lista'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Cuadrícula'), findsOneWidget);
  });

  testWidgets('boton de papelera elimina un alumno y Deshacer lo restaura', (
    tester,
  ) async {
    await _pump(tester, roster: _roster(), scale: 1.0);

    // Exact name: "Alumno Número 1" is also a prefix of the 10th, 11th and 12th
    // cards, and the undo snackbar repeats the name of the removed student.
    const removed = 'Alumno Número 1 Apellido Compuesto';

    await tester.tap(find.byTooltip('Eliminar a $removed'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(removed), findsNothing);
    expect(find.text('Deshacer'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.text(removed), findsOneWidget);
  });
}
