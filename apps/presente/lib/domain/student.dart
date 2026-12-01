/// The attendance domain. Pure Dart: no Flutter, no plugins.
/// Three states, one tap away from each other. The cycle is deliberately short:
/// passing attendance in a classroom is a rapid, repetitive action.
enum AttendanceStatus {
  present('Presente'),
  late('Retardo'),
  absent('Ausente');

  const AttendanceStatus(this.label);

  final String label;

  AttendanceStatus get next {
    if (this == AttendanceStatus.absent) return AttendanceStatus.present;
    if (this == AttendanceStatus.present) return AttendanceStatus.late;
    return AttendanceStatus.absent;
  }
}

class Student {
  const Student({
    required this.id,
    required this.name,
    this.status = AttendanceStatus.absent,
  });

  final String id;
  final String name;
  final AttendanceStatus status;

  Student copyWith({AttendanceStatus? status}) {
    return Student(id: id, name: name, status: status ?? this.status);
  }

  Map<String, String> toJson() => {'id': id, 'name': name};

  static Student? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String || name is! String || name.trim().isEmpty) return null;
    // Status is never persisted: a new day starts unmarked.
    return Student(id: id, name: name);
  }
}
