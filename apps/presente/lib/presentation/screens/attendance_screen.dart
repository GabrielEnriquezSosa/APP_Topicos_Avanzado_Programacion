import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/campus_theme.dart';
import '../../domain/attendance_summary.dart';
import '../../domain/student.dart';
import '../state/attendance_controller.dart';
import '../widgets/crest.dart';
import '../widgets/progress_ring.dart';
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

Color _statusColor(AttendanceStatus status) {
  if (status == AttendanceStatus.present) return Campus.success;
  if (status == AttendanceStatus.late) return Campus.warning;
  return Campus.inkSoft;
}

void _showUndo(BuildContext context, String message, VoidCallback onUndo) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 13.5, color: Campus.ink),
        ),
        backgroundColor: Campus.surface,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(Campus.s16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Campus.radiusCard),
          side: const BorderSide(color: Campus.rule),
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Deshacer',
          textColor: Campus.burgundy,
          onPressed: onUndo,
        ),
      ),
    );
}

/// The single screen of Presente: crest and date up top, the day summary, the
/// roster, and the bulk action at the bottom. Every destructive move is
/// reversible instead of confirmed.
class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rosterAsync = ref.watch(attendanceProvider);
    final summary = ref.watch(attendanceSummaryProvider);
    final roster = rosterAsync.valueOrNull ?? const <Student>[];
    final notifier = ref.read(attendanceProvider.notifier);
    final instant = MediaQuery.of(context).disableAnimations;

    Future<void> openAddSheet() async {
      final before = notifier.snapshot();
      final name = await showAddStudentSheet(context);
      if (name == null) return;
      await notifier.add(name);
      if (!context.mounted) return;
      _showUndo(context, '$name agregado', () => notifier.restore(before));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Campus.s16,
            Campus.s12,
            Campus.s16,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(
                onAdd: openAddSheet,
                complete: summary.isComplete,
                instant: instant,
              ),
              const SizedBox(height: Campus.s16),
              _SummaryCard(summary: summary, instant: instant),
              // The brass line under the summary: it appears when every
              // student is marked, over the seal duration.
              AnimatedContainer(
                duration: instant ? Duration.zero : Campus.seal,
                height: 1,
                color: summary.isComplete
                    ? Campus.brass
                    : Campus.brass.withValues(alpha: 0),
              ),
              const SizedBox(height: Campus.s8),
              Expanded(
                child: rosterAsync.when(
                  loading: () => const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Campus.burgundy,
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
                      instant: instant,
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
              const SizedBox(height: Campus.s12),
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
              const SizedBox(height: Campus.s12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Institutional masthead: seal, small-caps eyebrow, serif wordmark and the
/// date in serif italic. The add button is a thin outlined square.
class _Header extends StatelessWidget {
  const _Header({
    required this.onAdd,
    required this.complete,
    required this.instant,
  });

  final Future<void> Function() onAdd;
  final bool complete;
  final bool instant;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CrestShimmer(enabled: complete, size: 40),
        const SizedBox(width: Campus.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('REGISTRO DE ASISTENCIA', style: label()),
              const SizedBox(height: 2),
              Text('PRESENTE', style: displayStyle()),
              const SizedBox(height: 2),
              Text(
                _todayLabel(),
                style: displayStyle(
                  size: 13,
                  color: Campus.inkSoft,
                  fontStyle: FontStyle.italic,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: Campus.s12),
        Semantics(
          button: true,
          label: 'Agregar alumno',
          child: Material(
            color: Campus.surface,
            borderRadius: BorderRadius.circular(Campus.radiusCard),
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(Campus.radiusCard),
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Campus.radiusCard),
                  border: Border.all(color: Campus.rule),
                ),
                child: const Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 19,
                  color: Campus.inkSoft,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The day at a glance: determinate ring, three counts in tabular figures and
/// the distribution bar, all separated from the roster by a 1px rule.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.instant});

  final AttendanceSummary summary;
  final bool instant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Campus.s16),
      decoration: BoxDecoration(
        color: Campus.surface,
        borderRadius: BorderRadius.circular(Campus.radiusCard),
        border: Border.all(color: Campus.rule),
      ),
      child: Row(
        children: [
          ProgressRing(marked: summary.marked, total: summary.total),
          const SizedBox(width: Campus.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatItem(
                  text: 'PRESENTES',
                  value: summary.present,
                  color: Campus.success,
                ),
                const SizedBox(height: Campus.s8),
                _StatItem(
                  text: 'RETARDOS',
                  value: summary.late,
                  color: Campus.warning,
                ),
                const SizedBox(height: Campus.s8),
                _StatItem(
                  text: 'AUSENTES',
                  value: summary.absent,
                  color: Campus.inkSoft,
                ),
                const SizedBox(height: Campus.s12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: SizedBox(
                    height: 3,
                    child: Row(
                      children: [
                        if (summary.present > 0)
                          Expanded(
                            flex: summary.present,
                            child: Container(color: Campus.success),
                          ),
                        if (summary.late > 0)
                          Expanded(
                            flex: summary.late,
                            child: Container(color: Campus.warning),
                          ),
                        if (summary.absent > 0)
                          Expanded(
                            flex: summary.absent,
                            child: Container(color: Campus.rule),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: Campus.s8),
                Text(
                  summary.total == 0
                      ? 'Sin alumnos en la lista'
                      : '${summary.marked} de ${summary.total} marcados',
                  style: TextStyle(fontSize: 11.5, color: Campus.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.text,
    required this.value,
    required this.color,
  });

  final String text;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Ledger line: label left, count right. Three columns next to the ring do
    // not fit a narrow phone, and a wrapped label reads as a glitch.
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: label(),
            softWrap: false,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: Campus.s8),
        Text('$value', style: dataStyle(size: 18, color: color)),
      ],
    );
  }
}

class _Roster extends StatelessWidget {
  const _Roster({
    required this.students,
    required this.instant,
    required this.onCycle,
    required this.onRemove,
  });

  final List<Student> students;
  final bool instant;
  final void Function(Student) onCycle;
  final void Function(Student) onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Campus.s8),
      itemCount: students.length,
      separatorBuilder: (_, _) => const SizedBox(height: Campus.s8),
      itemBuilder: (context, index) {
        final student = students[index];
        return Dismissible(
          key: ValueKey(student.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => onRemove(student),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: Campus.s24),
            decoration: BoxDecoration(
              color: Campus.danger.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(Campus.radiusRow),
              border: Border.all(color: Campus.danger.withValues(alpha: 0.4)),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: Campus.danger,
              size: 20,
            ),
          ),
          child: _StudentRow(
            student: student,
            instant: instant,
            onTap: () => onCycle(student),
          ),
        );
      },
    );
  }
}

/// One student: avatar tinted with the status colour at 12% alpha, name in
/// Inter 600, and an outlined status pill (dot + 11.5 label) that never reads
/// as a button. The border and the pill cross-fade over 180ms.
class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.instant,
    required this.onTap,
  });

  final Student student;
  final bool instant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(student.status);
    final borderColor = student.status == AttendanceStatus.absent
        ? Campus.rule
        : color.withValues(alpha: 0.35);
    final duration = instant ? Duration.zero : Campus.state;

    return Semantics(
      button: true,
      label:
          '${student.name}, ${student.status.label}. Toca para cambiar el estado.',
      child: Material(
        color: Campus.surface,
        borderRadius: BorderRadius.circular(Campus.radiusRow),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Campus.radiusRow),
          child: AnimatedContainer(
            duration: duration,
            padding: const EdgeInsets.symmetric(
              horizontal: Campus.s12,
              vertical: Campus.s12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Campus.radiusRow),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    _initials(student.name),
                    style: dataStyle(
                      size: 13,
                      color: color,
                    ).copyWith(letterSpacing: 0.2),
                  ),
                ),
                const SizedBox(width: Campus.s12),
                Expanded(
                  child: Text(
                    student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: Campus.sans,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Campus.ink,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                const SizedBox(width: Campus.s8),
                // Fade + 4px vertical slide, 180ms, linear: no bounce, no
                // scale. The dot keeps it from reading as a button.
                AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: Curves.linear,
                  switchOutCurve: Curves.linear,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: AnimatedBuilder(
                        animation: animation,
                        builder: (context, _) => Transform.translate(
                          offset: Offset(0, 4 * (1 - animation.value)),
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: _StatusPill(
                    key: ValueKey(student.status),
                    status: student.status,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({super.key, required this.status});

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Campus.s8, vertical: 3),
      decoration: BoxDecoration(
        color: Campus.surface,
        borderRadius: BorderRadius.circular(Campus.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Burgundy primary action plus an outlined square reset. This is the only
/// place allowed a (very soft) shadow.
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
    return Container(
      decoration: BoxDecoration(
        color: Campus.paper,
        boxShadow: [
          BoxShadow(
            color: Campus.ink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.only(top: Campus.s12),
      child: Row(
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
                  backgroundColor: Campus.burgundy,
                  foregroundColor: Campus.surface,
                  disabledBackgroundColor: Campus.rule,
                  disabledForegroundColor: Campus.inkSoft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Campus.radiusCard),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: Campus.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: Campus.s12),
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
                  foregroundColor: Campus.inkSoft,
                  side: const BorderSide(color: Campus.rule),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Campus.radiusCard),
                  ),
                ),
                child: const Icon(Icons.refresh_rounded, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Faded seal behind a serif heading and a text button. Scrollable so the
/// empty state survives a 200% system font instead of overflowing the body,
/// while still centring when there is room.
class _EmptyRoster extends StatelessWidget {
  const _EmptyRoster({required this.onAdd});

  final Future<void> Function() onAdd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                IgnorePointer(
                  child: Opacity(opacity: 0.08, child: CampusCrest(size: 210)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Campus.s24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('La lista está vacía', style: displayStyle()),
                      const SizedBox(height: Campus.s8),
                      Text(
                        'Agrega al primer alumno para\nempezar a pasar lista.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: Campus.inkSoft,
                        ),
                      ),
                      const SizedBox(height: Campus.s24),
                      TextButton(
                        onPressed: onAdd,
                        style: TextButton.styleFrom(
                          foregroundColor: Campus.burgundy,
                        ),
                        child: const Text(
                          'Agregar alumno',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: Campus.sans,
                          ),
                        ),
                      ),
                    ],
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
            color: Campus.danger,
          ),
          const SizedBox(height: Campus.s12),
          Text(
            'No se pudo cargar la lista',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Campus.ink,
              fontFamily: Campus.sans,
            ),
          ),
          const SizedBox(height: Campus.s4),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Campus.inkSoft),
          ),
        ],
      ),
    );
  }
}
