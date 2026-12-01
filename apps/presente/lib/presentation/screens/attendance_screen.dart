import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/grafito.dart';
import '../../domain/attendance_summary.dart';
import '../../domain/student.dart';
import '../state/attendance_controller.dart';
import 'add_student_sheet.dart';

const List<String> _weekdays = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

const List<String> _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

String _todayLabel() {
  final now = DateTime.now();
  final weekday = _weekdays[now.weekday - 1];
  final month = _months[now.month - 1];
  return '${weekday[0].toUpperCase()}${weekday.substring(1)} ${now.day} de $month';
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts[0].substring(0, 1)}${parts[1].substring(0, 1)}'.toUpperCase();
}

({Color color, IconData icon}) _statusVisual(AttendanceStatus status) {
  if (status == AttendanceStatus.present) {
    return (color: Grafito.success, icon: Icons.check_circle_rounded);
  }
  if (status == AttendanceStatus.late) {
    return (color: Grafito.warning, icon: Icons.schedule_rounded);
  }
  return (color: Grafito.inkFaint, icon: Icons.remove_circle_outline_rounded);
}

void _showUndo(BuildContext context, String message, VoidCallback onUndo) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 13.5, color: Grafito.ink),
        ),
        backgroundColor: Grafito.raised,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(Grafito.s16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Grafito.border),
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: Grafito.accent,
          onPressed: onUndo,
        ),
      ),
    );
}

/// The single screen of Presente: summary on top, roster below, bulk action at
/// the bottom. Every destructive move is reversible instead of confirmed.
class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rosterAsync = ref.watch(attendanceProvider);
    final summary = ref.watch(attendanceSummaryProvider);
    final roster = rosterAsync.valueOrNull ?? const <Student>[];
    final notifier = ref.read(attendanceProvider.notifier);

    Future<void> openAddSheet() async {
      final before = notifier.snapshot();
      final name = await showAddStudentSheet(context);
      if (name == null) return;
      await notifier.add(name);
      if (!context.mounted) return;
      _showUndo(context, '$name agregado', () => notifier.restore(before));
    }

    return Scaffold(
      body: Stack(
        children: [
          const GrafitoGlow(alignment: Alignment(0, -1.3)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Grafito.s16,
                Grafito.s8,
                Grafito.s16,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(onAdd: openAddSheet),
                  const SizedBox(height: Grafito.s16),
                  _SummaryCard(summary: summary),
                  const SizedBox(height: Grafito.s16),
                  Expanded(
                    child: rosterAsync.when(
                      loading: () => const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Grafito.accent,
                            ),
                          ),
                        ),
                      ),
                      error: (error, _) => _ErrorState(message: '$error'),
                      data: (students) {
                        if (students.isEmpty) {
                          return _EmptyRoster(onAdd: openAddSheet);
                        }
                        return _Roster(
                          students: students,
                          onCycle: (student) {
                            HapticFeedback.selectionClick();
                            notifier.cycleStatus(student.id);
                          },
                          onRemove: (student) {
                            final before = notifier.snapshot();
                            notifier.remove(student.id);
                            _showUndo(
                              context,
                              '${student.name} salió de la lista',
                              () => notifier.restore(before),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: Grafito.s12),
                  _BottomBar(
                    enabled: roster.isNotEmpty,
                    complete: summary.isComplete,
                    onMarkAll: () {
                      HapticFeedback.mediumImpact();
                      final before = notifier.markAll(AttendanceStatus.present);
                      _showUndo(
                        context,
                        'Todos marcados como presentes',
                        () => notifier.restore(before),
                      );
                    },
                    onReset: () {
                      HapticFeedback.mediumImpact();
                      final before = notifier.markAll(AttendanceStatus.absent);
                      _showUndo(
                        context,
                        'Asistencia reiniciada',
                        () => notifier.restore(before),
                      );
                    },
                  ),
                  const SizedBox(height: Grafito.s12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});

  final Future<void> Function() onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Grafito.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: Grafito.s8),
                  Text(
                    'PRESENTE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: Grafito.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Grafito.s8),
              Text(
                _todayLabel(),
                style: TextStyle(
                  fontSize: 13,
                  color: Grafito.inkFaint,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Agregar alumno',
          child: Material(
            color: Grafito.surface,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Grafito.border),
                ),
                child: const Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 19,
                  color: Grafito.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final AttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Grafito.s16),
      decoration: BoxDecoration(
        color: Grafito.surface,
        borderRadius: BorderRadius.circular(Grafito.radiusCard),
        border: Border.all(color: Grafito.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'PRESENTES',
                  value: summary.present,
                  color: Grafito.success,
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: 'RETARDOS',
                  value: summary.late,
                  color: Grafito.warning,
                ),
              ),
              Expanded(
                child: _StatItem(
                  label: 'AUSENTES',
                  value: summary.absent,
                  color: Grafito.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: Grafito.s16),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  if (summary.present > 0)
                    Expanded(
                      flex: summary.present,
                      child: Container(color: Grafito.success),
                    ),
                  if (summary.late > 0)
                    Expanded(
                      flex: summary.late,
                      child: Container(color: Grafito.warning),
                    ),
                  if (summary.absent > 0)
                    Expanded(
                      flex: summary.absent,
                      child: Container(color: Grafito.border),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Grafito.s8),
          Text(
            summary.total == 0
                ? 'Sin alumnos en la lista'
                : '${summary.marked} de ${summary.total} marcados',
            style: TextStyle(fontSize: 11.5, color: Grafito.inkFaint),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: monoText(
            size: 28,
            weight: FontWeight.w700,
            color: color,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: overline()),
      ],
    );
  }
}

class _Roster extends StatelessWidget {
  const _Roster({
    required this.students,
    required this.onCycle,
    required this.onRemove,
  });

  final List<Student> students;
  final void Function(Student) onCycle;
  final void Function(Student) onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Grafito.s8),
      itemCount: students.length,
      separatorBuilder: (_, _) => const SizedBox(height: Grafito.s8),
      itemBuilder: (context, index) {
        final student = students[index];
        return Dismissible(
          key: ValueKey(student.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => onRemove(student),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: Grafito.s24),
            decoration: BoxDecoration(
              color: Grafito.danger.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(Grafito.radiusKey),
              border: Border.all(color: Grafito.danger.withValues(alpha: 0.4)),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Grafito.danger,
              size: 20,
            ),
          ),
          child: _StudentRow(student: student, onTap: () => onCycle(student)),
        );
      },
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.student, required this.onTap});

  final Student student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visual = _statusVisual(student.status);
    final isPresent = student.status == AttendanceStatus.present;

    return Semantics(
      button: true,
      label:
          '${student.name}, ${student.status.label}. Toca para cambiar el estado.',
      child: Material(
        color: Grafito.surface,
        borderRadius: BorderRadius.circular(Grafito.radiusKey),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Grafito.radiusKey),
          child: AnimatedContainer(
            duration: Grafito.quick,
            padding: const EdgeInsets.symmetric(
              horizontal: Grafito.s12,
              vertical: Grafito.s12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Grafito.radiusKey),
              border: Border.all(
                color: isPresent
                    ? Grafito.success.withValues(alpha: 0.35)
                    : Grafito.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: visual.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _initials(student.name),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: visual.color,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(width: Grafito.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: Grafito.ink,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        student.status.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: visual.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(visual.icon, size: 20, color: visual.color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.enabled,
    required this.complete,
    required this.onMarkAll,
    required this.onReset,
  });

  final bool enabled;
  final bool complete;
  final VoidCallback onMarkAll;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: enabled ? onMarkAll : null,
              icon: Icon(
                complete ? Icons.done_all_rounded : Icons.groups_rounded,
                size: 18,
              ),
              label: Text(complete ? 'Todos presentes' : 'Marcar presentes'),
              style: FilledButton.styleFrom(
                backgroundColor: Grafito.accent,
                foregroundColor: Grafito.accentInk,
                disabledBackgroundColor: Grafito.raised,
                disabledForegroundColor: Grafito.inkFaint,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Grafito.radiusKey),
                ),
                textStyle: const TextStyle(
                          fontFamily: Grafito.sans,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: Grafito.s12),
        Semantics(
          button: true,
          label: 'Reiniciar asistencia',
          child: SizedBox(
            width: 54,
            height: 54,
            child: OutlinedButton(
              onPressed: enabled ? onReset : null,
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: Grafito.inkMuted,
                side: const BorderSide(color: Grafito.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Grafito.radiusKey),
                ),
              ),
              child: const Icon(Icons.refresh_rounded, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyRoster extends StatelessWidget {
  const _EmptyRoster({required this.onAdd});

  final Future<void> Function() onAdd;

  @override
  Widget build(BuildContext context) {
    // Scrollable so the empty state survives a 200% system font instead of
    // overflowing the body, while still centring when there is room.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.groups_2_outlined,
                  size: 44,
                  color: Grafito.inkFaint.withValues(alpha: 0.7),
                ),
                const SizedBox(height: Grafito.s16),
                const Text(
                  'La lista está vacía',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Grafito.ink,
                  ),
                ),
                const SizedBox(height: Grafito.s8),
                Text(
                  'Agrega al primer alumno para\nempezar a pasar lista.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Grafito.inkMuted,
                  ),
                ),
                const SizedBox(height: Grafito.s24),
                TextButton(
                  onPressed: onAdd,
                  style: TextButton.styleFrom(foregroundColor: Grafito.accent),
                  child: const Text(
                    'Agregar alumno',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 32,
            color: Grafito.danger,
          ),
          const SizedBox(height: Grafito.s12),
          Text(
            'No se pudo cargar la lista',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Grafito.ink,
            ),
          ),
          const SizedBox(height: Grafito.s4),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Grafito.inkFaint),
          ),
        ],
      ),
    );
  }
}
