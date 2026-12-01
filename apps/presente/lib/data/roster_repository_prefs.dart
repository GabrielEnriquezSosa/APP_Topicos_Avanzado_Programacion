import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/roster_repository.dart';
import '../domain/student.dart';

/// SharedPreferences-backed implementation of [RosterRepository].
///
/// Storage contract: one key ('presente.roster.v1') holding a StringList of
/// `jsonEncode({'id','name'})` entries. Attendance statuses are never
/// persisted: a new day starts unmarked. When storage is empty or absent the
/// same 12 seed students are returned so the app is demoable on a fresh
/// install.
class SharedPreferencesRosterRepository implements RosterRepository {
  static const String _key = 'presente.roster.v1';

  /// Seed roster so the app is demoable on a fresh install. The teacher
  /// replaces these names from the app itself: adding a student is part of the
  /// flow.
  static const List<String> _seedNames = [
    'Ana Ruiz',
    'Bruno Salas',
    'Carla Méndez',
    'Diego Ortiz',
    'Elena Vargas',
    'Fabián Cruz',
    'Gabriela Ríos',
    'Hugo Navarro',
    'Itzel Ramos',
    'Javier Peña',
    'Karla Domínguez',
    'Luis Beltrán',
  ];

  @override
  Future<List<Student>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_key);

    if (stored == null || stored.isEmpty) {
      final seeded = <Student>[
        for (var i = 0; i < _seedNames.length; i++)
          Student(id: 'seed-$i', name: _seedNames[i]),
      ];
      await save(seeded);
      return seeded;
    }

    final students = <Student>[];
    for (final raw in stored) {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final student = Student.fromJson(decoded);
        if (student != null) students.add(student);
      }
    }
    return students;
  }

  @override
  Future<void> save(List<Student> students) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [
      for (final student in students) jsonEncode(student.toJson()),
    ]);
  }
}
