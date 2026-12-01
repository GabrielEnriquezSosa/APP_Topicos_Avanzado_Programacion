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

/// The single screen of Presente: a solid navy masthead, the summary card
/// overlapping it, the roster, and the bulk action at the bottom. Every
/// destructive move is reversible instead of confirmed.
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // At 200% system font the masthead and the summary grow past the
            // viewport. They scroll inside a bounded block instead of pushing
            // the roster off the screen.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.62,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Masthead(
                      onAdd: openAddSheet,
                      complete: summary.isComplete,
                    ),
                    // The summary card rides up over the masthead: Transform.translate
                    // moves it 26px into the navy while its layout slot stays put, so
                    // the content below starts where the visual card ends.
                    Transform.translate(
                      offset: const Offset(0, -26),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Campus.s16,
                        ),
                        child: _SummaryCard(summary: summary, instant: instant),
                      ),
                    ),
                    // The brass line under the summary: it appears when every
                    // student is marked, over the seal duration.
                    AnimatedContainer(
                      duration: instant ? Duration.zero : Campus.seal,
                      height: 1,
                      margin: const EdgeInsets.symmetric(
                        horizontal: Campus.s16,
                      ),
                      color: summary.isComplete
                          ? Campus.brass
                          : Campus.brass.withValues(alpha: 0),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(count: roster.length),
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
                ],
              ),
            ),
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
          ],
        ),
      ),
    );
  }
}

/// Institutional masthead on solid navy: the crest on a cream circle, the
/// brass eyebrow, the serif wordmark in cream, the date at 80% and the brass
/// outlined add button. Rounded only at the bottom; the summary card overlaps
/// its lower edge.
class _Masthead extends StatelessWidget {
  const _Masthead({required this.onAdd, required this.complete});

  final Future<void> Function() onAdd;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 196),
      padding: const EdgeInsets.fromLTRB(
        Campus.s20,
        Campus.s24,
        Campus.s20,
        44,
      ),
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Campus.navy,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Campus.cream,
              shape: BoxShape.circle,
            ),
            child: CrestShimmer(enabled: complete, size: 34),
          ),
          const SizedBox(width: Campus.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'REGISTRO DE ASISTENCIA',
                  style: label(color: Campus.brass)
                      .copyWith(fontSize: 9.5, letterSpacing: 2.4),
                ),
                const SizedBox(height: Campus.s4),
                // FittedBox so the wordmark survives a 200% system font on a
                // narrow phone instead of being clipped.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'PRESENTE',
                    style: displayStyle(size: 32, color: Campus.cream),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _todayLabel(),
                  style: displayStyle(
                    size: 13,
                    color: Campus.cream.withValues(alpha: 0.8),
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
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(Campus.radiusCard),
              child: InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(Campus.radiusCard),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Campus.radiusCard),
                    border: Border.all(color: Campus.brass, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 20,
                    color: Campus.brass,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small-caps section header: the roster name, a brass hairline and the
/// count, the way a printed attendance ledger separates its blocks.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Campus.s16,
        Campus.s16,
        Campus.s16,
        Campus.s12,
      ),
      child: Row(
        children: [
          Text('LISTA', style: label()),
          const SizedBox(width: Campus.s12),
          Expanded(
            child: Container(
              height: 1,
              color: Campus.brass.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(width: Campus.s12),
          Flexible(
            child: Text(
              count == 1 ? '1 alumno' : '$count alumnos',
              style: label(),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// The day at a glance, floating over the masthead edge: a thick
/// determinate ring and one tinted status row per state, each with a 3px
/// accent bar. This card carries the only soft shadow the app allows.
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
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Campus.navy.withValues(alpha: 0.1),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ProgressRing(marked: summary.marked, total: summary.total),
          const SizedBox(width: Campus.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusRow(
                  text: 'PRESENTES',
                  value: summary.present,
                  color: Campus.success,
                ),
                const SizedBox(height: Campus.s8),
                _StatusRow(
                  text: 'RETARDOS',
                  value: summary.late,
                  color: Campus.warning,
                ),
                const SizedBox(height: Campus.s8),
                _StatusRow(
                  text: 'AUSENTES',
                  value: summary.absent,
                  color: Campus.inkSoft,
                ),
                const SizedBox(height: Campus.s12),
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

/// One tinted ledger row: 3px status accent on the left edge, small-caps
/// label in navy, and the count right-aligned in the status colour.
class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.text,
    required this.value,
    required this.color,
  });

  final String text;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Campus.radiusRow),
      child: Container(
        color: color.withValues(alpha: 0.08),
        child: Row(
          children: [
            Container(width: 3, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Campus.s12,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style: label(color: Campus.navy),
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: Campus.s8),
                    Text('$value', style: dataStyle(size: 20, color: color)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
      padding: const EdgeInsets.fromLTRB(Campus.s16, 0, Campus.s16, Campus.s8),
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
              borderRadius: BorderRadius.circular(Campus.radiusCard),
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

/// One student: a white card with a 1px rule border and a 4px status accent
/// bar on the left edge; the status is also carried by the filled pill (dot +
/// label on a 14% tint of the status colour). Tap-to-cycle and the 180ms
/// cross-fade behave exactly as before.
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
    final duration = instant ? Duration.zero : Campus.state;

    return Semantics(
      button: true,
      label:
          '${student.name}, ${student.status.label}. Toca para cambiar el estado.',
      child: Material(
        color: Campus.surface,
        borderRadius: BorderRadius.circular(Campus.radiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Campus.radiusCard),
          child: AnimatedContainer(
            duration: duration,
            decoration: const BoxDecoration(
              border: Border.fromBorderSide(BorderSide(color: Campus.rule)),
            ),
            // IntrinsicHeight gives the 4px accent bar the real row height:
            // stretch on an unbounded ListView child would force infinite
            // height constraints.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedContainer(duration: duration, width: 4, color: color),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Campus.s12,
                        vertical: Campus.s12,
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
                          // Fade + 4px vertical slide, 180ms, linear: no bounce,
                          // no scale. The dot keeps it from reading as a button.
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
                                    offset: Offset(
                                      0,
                                      4 * (1 - animation.value),
                                    ),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Filled status pill: a 14% tint of the status colour, the text in the
/// status colour, no outline.
class _StatusPill extends StatelessWidget {
  const _StatusPill({super.key, required this.status});

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Campus.s8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Campus.radiusPill),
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

/// Burgundy primary action plus an outlined square reset, framed by a full
/// brass hairline on top.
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 1, color: Campus.brass),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Campus.s16,
            Campus.s12,
            Campus.s16,
            Campus.s12,
          ),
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
                    label: Text(
                      complete ? 'Todos presentes' : 'Marcar presentes',
                    ),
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
        ),
      ],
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
