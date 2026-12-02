import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/roster_repository_prefs.dart';
import '../../domain/attendance_summary.dart';
import '../../domain/roster_repository.dart';
import '../../domain/student.dart';

/// The app's only persistence seam lives here so any ProviderContainer (the
/// real app, or a test) can swap the implementation with one override.
final rosterRepositoryProvider = Provider<RosterRepository>((ref) {
  return SharedPreferencesRosterRepository();
});

final attendanceProvider =
    AsyncNotifierProvider<AttendanceNotifier, List<Student>>(
      AttendanceNotifier.new,
    );

final attendanceSummaryProvider = Provider<AttendanceSummary>((ref) {
  final roster = ref.watch(attendanceProvider).valueOrNull ?? const <Student>[];
  var present = 0;
  var late = 0;
  var absent = 0;
  for (final student in roster) {
    if (student.status == AttendanceStatus.present) {
      present++;
    } else if (student.status == AttendanceStatus.late) {
      late++;
    } else {
      absent++;
    }
  }
  return AttendanceSummary(present: present, late: late, absent: absent);
});

class AttendanceNotifier extends AsyncNotifier<List<Student>> {
  @override
  Future<List<Student>> build() {
    return ref.watch(rosterRepositoryProvider).load();
  }

  Future<void> _persist(List<Student> students) {
    return ref.read(rosterRepositoryProvider).save(students);
  }

  List<Student> snapshot() {
    return List<Student>.unmodifiable(state.valueOrNull ?? const <Student>[]);
  }

  void cycleStatus(String id) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncData([
      for (final student in current)
        if (student.id == id)
          student.copyWith(status: student.status.next)
        else
          student,
    ]);
  }

  /// Applies one status to everyone and returns the previous list so the UI can
  /// offer a real undo instead of a confirmation dialog.
  List<Student> markAll(AttendanceStatus status) {
    final before = snapshot();
    final current = state.valueOrNull ?? const <Student>[];
    state = AsyncData([
      for (final student in current) student.copyWith(status: status),
    ]);
    return before;
  }

  void restore(List<Student> students) {
    final previous = state.valueOrNull ?? const <Student>[];
    final membershipChanged =
        previous.length != students.length ||
        [for (final s in previous) s.id].join(',') !=
            [for (final s in students) s.id].join(',');
    state = AsyncData(students);
    if (membershipChanged) {
      unawaited(_persist(students));
    }
  }

  Future<void> add(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final current = state.valueOrNull ?? const <Student>[];
    final next = [
      ...current,
      Student(
        id: 'added-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
      ),
    ];
    state = AsyncData(next);
    await _persist(next);
  }

  Future<void> remove(String id) async {
    final current = state.valueOrNull ?? const <Student>[];
    final next = [
      for (final student in current)
        if (student.id != id) student,
    ];
    state = AsyncData(next);
    await _persist(next);
  }
}
