import 'student.dart';

/// The single persistence boundary of the app. Presentation depends on this
/// interface, never on how the roster is actually stored; tests swap in a fake.
abstract interface class RosterRepository {
  Future<List<Student>> load();

  Future<void> save(List<Student> students);
}
