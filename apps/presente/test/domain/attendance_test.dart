import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:presente/domain/attendance_summary.dart';
import 'package:presente/domain/roster_repository.dart';
import 'package:presente/domain/student.dart';
import 'package:presente/presentation/state/attendance_controller.dart';

/// In-memory stand-in for the SharedPreferences repository: same interface,
/// no storage, so the notifier's rules can be tested in isolation.
class FakeRosterRepository implements RosterRepository {
  FakeRosterRepository([List<Student>? initial]) : _store = [...?initial];

  List<Student> _store;

  @override
  Future<List<Student>> load() async => List.of(_store);

  @override
  Future<void> save(List<Student> students) async {
    _store = List.of(students);
  }
}

const _ana = Student(id: 'a', name: 'Ana');
const _bruno = Student(id: 'b', name: 'Bruno');
const _carla = Student(id: 'c', name: 'Carla');

void main() {
  final containers = <ProviderContainer>[];

  ProviderContainer makeContainer(FakeRosterRepository repository) {
    final container = ProviderContainer(
      overrides: [rosterRepositoryProvider.overrideWithValue(repository)],
    );
    containers.add(container);
    return container;
  }

  tearDown(() {
    for (final container in containers) {
      container.dispose();
    }
    containers.clear();
  });

  group('AttendanceStatus.next', () {
    test('cycles absent -> present -> late -> absent', () {
      expect(AttendanceStatus.absent.next, AttendanceStatus.present);
      expect(AttendanceStatus.present.next, AttendanceStatus.late);
      expect(AttendanceStatus.late.next, AttendanceStatus.absent);
    });
  });

  group('AttendanceSummary', () {
    test('computes total, marked, ratio and isComplete', () {
      const summary = AttendanceSummary(present: 3, late: 1, absent: 2);
      expect(summary.total, 6);
      expect(summary.marked, 4);
      expect(summary.ratio, closeTo(4 / 6, 1e-9));
      expect(summary.isComplete, isFalse);
    });

    test('ratio is 0 when the roster is empty', () {
      const empty = AttendanceSummary(present: 0, late: 0, absent: 0);
      expect(empty.total, 0);
      expect(empty.marked, 0);
      expect(empty.ratio, 0);
      expect(empty.isComplete, isFalse);
    });

    test('isComplete when every student is marked', () {
      const complete = AttendanceSummary(present: 2, late: 1, absent: 0);
      expect(complete.isComplete, isTrue);
    });
  });

  group('AttendanceNotifier with a fake repository', () {
    test(
      'cycleStatus advances one student and leaves others untouched',
      () async {
        final container = makeContainer(
          FakeRosterRepository([_ana, _bruno, _carla]),
        );
        final notifier = container.read(attendanceProvider.notifier);
        await container.read(attendanceProvider.future);

        notifier.cycleStatus('b');

        final roster = container.read(attendanceProvider).requireValue;
        expect(roster[0].status, AttendanceStatus.absent);
        expect(roster[1].status, AttendanceStatus.present);
        expect(roster[2].status, AttendanceStatus.absent);
      },
    );

    test(
      'markAll returns the previous list and marks everyone present',
      () async {
        final container = makeContainer(FakeRosterRepository([_ana, _bruno]));
        final notifier = container.read(attendanceProvider.notifier);
        await container.read(attendanceProvider.future);
        notifier.cycleStatus('a'); // absent -> present
        notifier.cycleStatus('a'); // present -> late

        final before = notifier.markAll(AttendanceStatus.present);

        expect(before[0].status, AttendanceStatus.late);
        expect(before[1].status, AttendanceStatus.absent);
        final roster = container.read(attendanceProvider).requireValue;
        expect(
          roster.every((student) => student.status == AttendanceStatus.present),
          isTrue,
        );
      },
    );

    test('restore puts the previous list back', () async {
      final container = makeContainer(FakeRosterRepository([_ana, _bruno]));
      final notifier = container.read(attendanceProvider.notifier);
      await container.read(attendanceProvider.future);
      notifier.cycleStatus('a'); // absent -> present
      notifier.cycleStatus('a'); // present -> late
      final before = notifier.markAll(AttendanceStatus.present);

      notifier.restore(before);

      final roster = container.read(attendanceProvider).requireValue;
      expect(roster[0].status, AttendanceStatus.late);
      expect(roster[1].status, AttendanceStatus.absent);
    });

    test(
      'add trims the name and ignores empty or whitespace-only names',
      () async {
        final container = makeContainer(FakeRosterRepository([_ana]));
        final notifier = container.read(attendanceProvider.notifier);
        await container.read(attendanceProvider.future);

        await notifier.add('   ');
        expect(container.read(attendanceProvider).requireValue, hasLength(1));

        await notifier.add('  David Ortiz  ');
        final roster = container.read(attendanceProvider).requireValue;
        expect(roster, hasLength(2));
        expect(roster.last.name, 'David Ortiz');
      },
    );

    test('restore after remove persists the restored membership', () async {
      final repository = FakeRosterRepository([_ana, _bruno, _carla]);
      final container = makeContainer(repository);
      final notifier = container.read(attendanceProvider.notifier);
      await container.read(attendanceProvider.future);
      final before = notifier.snapshot();

      await notifier.remove('b');
      expect(
        [for (final student in await repository.load()) student.id],
        ['a', 'c'],
      );

      notifier.restore(before);
      // restore() persists the membership change without blocking the tap.
      await pumpEventQueue();

      expect(
        [for (final student in await repository.load()) student.id],
        ['a', 'b', 'c'],
      );
    });

    test('remove drops only the requested id', () async {
      final container = makeContainer(
        FakeRosterRepository([_ana, _bruno, _carla]),
      );
      final notifier = container.read(attendanceProvider.notifier);
      await container.read(attendanceProvider.future);

      await notifier.remove('b');

      final roster = container.read(attendanceProvider).requireValue;
      expect([for (final student in roster) student.id], ['a', 'c']);
    });
  });
}
