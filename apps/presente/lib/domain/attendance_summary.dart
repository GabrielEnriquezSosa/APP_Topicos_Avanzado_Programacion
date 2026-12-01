/// Derived, read-only math over a day of attendance. Pure Dart: the UI renders
/// it, but it owns no state.
class AttendanceSummary {
  const AttendanceSummary({
    required this.present,
    required this.late,
    required this.absent,
  });

  final int present;
  final int late;
  final int absent;

  int get total => present + late + absent;
  int get marked => present + late;
  double get ratio => total == 0 ? 0 : marked / total;
  bool get isComplete => total > 0 && marked == total;
}
