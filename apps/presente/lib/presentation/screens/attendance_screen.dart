import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/attendance_summary.dart';
import '../../domain/student.dart';
import '../state/attendance_controller.dart';
import '../state/intro_provider.dart';
import '../theme/campus_theme.dart';
import 'add_student_sheet.dart';

IconData _stateIcon(AttendanceStatus status) {
  if (status == AttendanceStatus.present) return Icons.check_rounded;
  if (status == AttendanceStatus.late) return Icons.schedule_rounded;
  return Icons.close_rounded;
}

void _showUndo(
  BuildContext context,
  PulsePalette palette,
  String message,
  VoidCallback onUndo,
) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        margin: const EdgeInsets.all(Campus.s14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Campus.radiusTile),
          side: BorderSide(color: palette.snackbarBorder),
        ),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Deshacer', onPressed: onUndo),
      ),
    );
}

/// Aula Nocturna attendance screen: compact canvas-integrated app bar, live
/// telemetry strip with discrete per-student progress bar, 2-column tactile
/// grid (fitting 12 students without scrolling) with toggle to compact list,
/// and a bottom pill dock with reversible bulk actions.
class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  final ScrollController _rosterScroll = ScrollController();

  @override
  void dispose() {
    _rosterScroll.dispose();
    super.dispose();
  }

  void _revealLastStudent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_rosterScroll.hasClients) return;
      final target = _rosterScroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        _rosterScroll.jumpTo(target);
      } else {
        _rosterScroll.animateTo(
          target,
          duration: Campus.bar,
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = PulsePalette.of(context);
    final rosterAsync = ref.watch(attendanceProvider);
    final summary = ref.watch(attendanceSummaryProvider);
    final roster = rosterAsync.valueOrNull ?? const <Student>[];
    final viewMode = ref.watch(rosterViewModeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final notifier = ref.read(attendanceProvider.notifier);

    Future<void> openAddSheet() async {
      final before = notifier.snapshot();
      final name = await showAddStudentSheet(context);
      if (name == null) return;
      await notifier.add(name);
      if (!context.mounted) return;
      final nextCount =
          ref.read(attendanceProvider).valueOrNull?.length ?? roster.length + 1;
      _revealLastStudent();
      _showUndo(
        context,
        palette,
        '$name agregado · $nextCount en lista',
        () => notifier.restore(before),
      );
    }

    void remove(Student student) {
      final before = notifier.snapshot();
      notifier.remove(student.id);
      _showUndo(
        context,
        palette,
        '${student.name} eliminado',
        () => notifier.restore(before),
      );
    }

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // At 200% system font the header and telemetry grow taller; keep
              // them bounded so the roster always keeps usable height.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.45,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _AppHead(
                        palette: palette,
                        isDark: themeMode == ThemeMode.dark,
                        viewMode: viewMode,
                        onToggleTheme: () {
                          unawaited(
                            ref.read(themeModeProvider.notifier).toggle(),
                          );
                        },
                        onToggleView: () {
                          ref
                              .read(rosterViewModeProvider.notifier)
                              .state = viewMode == RosterViewMode.grid
                              ? RosterViewMode.list
                              : RosterViewMode.grid;
                        },
                        onAdd: openAddSheet,
                      ),
                      _TelemetryCard(
                        palette: palette,
                        summary: summary,
                        roster: roster,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: rosterAsync.when(
                  loading: () => Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          palette.accentBright,
                        ),
                      ),
                    ),
                  ),
                  error: (error, _) =>
                      _ErrorState(palette: palette, message: '$error'),
                  data: (_) {
                    if (roster.isEmpty) {
                      return _EmptyRoster(
                        palette: palette,
                        onAdd: openAddSheet,
                      );
                    }
                    return viewMode == RosterViewMode.grid
                        ? _RosterGrid(
                            palette: palette,
                            controller: _rosterScroll,
                            students: roster,
                            onCycle: (student) {
                              HapticFeedback.selectionClick();
                              notifier.cycleStatus(student.id);
                            },
                            onRemove: remove,
                          )
                        : _RosterList(
                            palette: palette,
                            controller: _rosterScroll,
                            students: roster,
                            onCycle: (student) {
                              HapticFeedback.selectionClick();
                              notifier.cycleStatus(student.id);
                            },
                            onRemove: remove,
                          );
                  },
                ),
              ),
              _ActionBar(
                palette: palette,
                enabled: roster.isNotEmpty,
                onMarkAll: () {
                  HapticFeedback.mediumImpact();
                  final before = notifier.markAll(AttendanceStatus.present);
                  _showUndo(
                    context,
                    palette,
                    'Todos marcados como presentes',
                    () => notifier.restore(before),
                  );
                },
                onReset: () {
                  HapticFeedback.mediumImpact();
                  final before = notifier.markAll(AttendanceStatus.absent);
                  _showUndo(
                    context,
                    palette,
                    'Pase de lista reiniciado',
                    () => notifier.restore(before),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact canvas-integrated header matching `.app-bar` in
/// `02-aula-nocturna.html`. At >1.3x text scale the controls wrap onto their
/// own row so nothing overflows a 390px phone.
class _AppHead extends StatelessWidget {
  const _AppHead({
    required this.palette,
    required this.isDark,
    required this.viewMode,
    required this.onToggleTheme,
    required this.onToggleView,
    required this.onAdd,
  });

  final PulsePalette palette;
  final bool isDark;
  final RosterViewMode viewMode;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleView;
  final Future<void> Function() onAdd;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Asistec',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: Campus.sans,
            fontSize: 19,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.38,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          Campus.groupLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: Campus.sans,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.05,
            color: palette.accentBright,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          formatTodayLabel(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: Campus.sans,
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: palette.ink3,
          ),
        ),
      ],
    );

    final controls = [
      IconButton(
        onPressed: onToggleTheme,
        tooltip: isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro',
        iconSize: 18,
        icon: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        ),
        style: IconButton.styleFrom(
          fixedSize: const Size(44, 44),
          minimumSize: const Size(44, 44),
          backgroundColor: palette.surface,
          foregroundColor: palette.accentBright,
          side: BorderSide(color: palette.lineStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Campus.radiusControl),
          ),
        ),
      ),
      OutlinedButton.icon(
        onPressed: onToggleView,
        icon: Icon(
          viewMode == RosterViewMode.grid
              ? Icons.format_list_bulleted_rounded
              : Icons.grid_view_rounded,
          size: 14,
          color: palette.accentBright,
        ),
        label: Text(viewMode == RosterViewMode.grid ? 'Lista' : 'Cuadrícula'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 9),
          backgroundColor: palette.surface,
          foregroundColor: palette.ink2,
          side: BorderSide(color: palette.lineStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Campus.radiusControl),
          ),
          textStyle: TextStyle(
            fontFamily: Campus.sans,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: palette.ink2,
          ),
        ),
      ),
      IconButton(
        onPressed: onAdd,
        tooltip: 'Agregar alumno',
        iconSize: 19,
        icon: const Icon(Icons.add_rounded),
        style: IconButton.styleFrom(
          fixedSize: const Size(44, 44),
          minimumSize: const Size(44, 44),
          backgroundColor: palette.isDark ? palette.accentSoft : palette.accent,
          foregroundColor: palette.isDark
              ? palette.accentBright
              : palette.primaryInk,
          side: BorderSide(
            color: palette.isDark
                ? palette.accentBright.withValues(alpha: 0.55)
                : palette.accent,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Campus.radiusControl),
          ),
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Campus.s16,
        Campus.s10,
        Campus.s16,
        Campus.s10,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                titles,
                const SizedBox(height: Campus.s8),
                Wrap(
                  spacing: Campus.s6,
                  runSpacing: Campus.s6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: controls,
                ),
              ],
            )
          : Row(
              children: [
                Expanded(child: titles),
                const SizedBox(width: Campus.s8),
                for (var i = 0; i < controls.length; i++) ...[
                  if (i > 0) const SizedBox(width: Campus.s6),
                  controls[i],
                ],
              ],
            ),
    );
  }
}

/// Live telemetry card matching `.telemetry` in `02-aula-nocturna.html`:
/// ratio `present/total`, attendance percentage, discrete per-student bar, and
/// three status counters.
class _TelemetryCard extends StatelessWidget {
  const _TelemetryCard({
    required this.palette,
    required this.summary,
    required this.roster,
  });

  final PulsePalette palette;
  final AttendanceSummary summary;
  final List<Student> roster;

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.of(context).disableAnimations;
    final pct = summary.total == 0
        ? 0
        : (summary.present * 100 / summary.total).round();

    return Container(
      margin: const EdgeInsets.fromLTRB(Campus.s16, 0, Campus.s16, Campus.s10),
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      decoration: BoxDecoration(
        color: palette.isDark ? null : palette.surface,
        gradient: palette.isDark
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.surface2, palette.surface],
              )
            : null,
        border: Border.all(color: palette.line),
        borderRadius: BorderRadius.circular(Campus.radiusTelemetry),
        boxShadow: palette.isDark
            ? null
            : [
                BoxShadow(
                  color: palette.ink.withValues(alpha: 0.06),
                  blurRadius: 16,
                  spreadRadius: -10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${summary.present}',
                          style: tabularStyle(
                            size: 26,
                            height: 1,
                            letterSpacing: -0.78,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '/',
                          style: tabularStyle(
                            size: 26,
                            height: 1,
                            weight: FontWeight.w500,
                            color: palette.ink3,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${summary.total}',
                          style: tabularStyle(
                            size: 26,
                            height: 1,
                            letterSpacing: -0.78,
                            color: palette.ink3,
                          ),
                        ),
                        const SizedBox(width: Campus.s6),
                        Text(
                          'presentes',
                          style: TextStyle(
                            fontFamily: Campus.sans,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.ink3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Campus.s10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$pct%',
                    style: tabularStyle(
                      size: 15,
                      height: 1,
                      color: palette.accentBright,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'ASISTENCIA',
                    style: TextStyle(
                      fontFamily: Campus.sans,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.95,
                      color: palette.ink3,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Semantics(
            label:
                '${summary.present} presentes, ${summary.late} retardos, '
                '${summary.absent} ausentes de ${summary.total} alumnos.',
            child: ExcludeSemantics(
              child: SizedBox(
                height: 8,
                child: roster.isEmpty
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.ink3.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      )
                    : Row(
                        children: [
                          for (var i = 0; i < roster.length; i++) ...[
                            if (i > 0) const SizedBox(width: 3),
                            Expanded(
                              child: AnimatedContainer(
                                duration: instant
                                    ? Duration.zero
                                    : Campus.state,
                                decoration: BoxDecoration(
                                  color: palette.roleFor(roster[i].status).main,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: Campus.s16,
            runSpacing: Campus.s4,
            children: [
              _TelemetryCount(
                icon: Icons.check_rounded,
                count: summary.present,
                label: 'presentes',
                color: palette.presentRole.bright,
              ),
              _TelemetryCount(
                icon: Icons.schedule_rounded,
                count: summary.late,
                label: 'retardos',
                color: palette.lateRole.bright,
              ),
              _TelemetryCount(
                icon: Icons.close_rounded,
                count: summary.absent,
                label: 'ausentes',
                color: palette.absentRole.bright,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TelemetryCount extends StatelessWidget {
  const _TelemetryCount({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final int count;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count $label',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
            Text('$count', style: tabularStyle(size: 12, color: color)),
          ],
        ),
      ),
    );
  }
}

/// 2-column grid built as paired rows: fits all 12 students cleanly on a
/// 390×844 phone at 1.0x without scrolling, while still growing vertically and
/// scrolling cleanly at 200% system font or larger rosters.
class _RosterGrid extends StatelessWidget {
  const _RosterGrid({
    required this.palette,
    required this.controller,
    required this.students,
    required this.onCycle,
    required this.onRemove,
  });

  final PulsePalette palette;
  final ScrollController controller;
  final List<Student> students;
  final ValueChanged<Student> onCycle;
  final ValueChanged<Student> onRemove;

  @override
  Widget build(BuildContext context) {
    final rowCount = (students.length + 1) ~/ 2;
    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(Campus.s16, 2, Campus.s16, Campus.s10),
      itemCount: rowCount,
      itemBuilder: (context, row) {
        final leftIndex = row * 2;
        final rightIndex = leftIndex + 1;
        return Padding(
          padding: EdgeInsets.only(bottom: row == rowCount - 1 ? 0 : Campus.s8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StudentCard(
                  palette: palette,
                  student: students[leftIndex],
                  onCycle: () => onCycle(students[leftIndex]),
                  onRemove: () => onRemove(students[leftIndex]),
                ),
              ),
              const SizedBox(width: Campus.s10),
              Expanded(
                child: rightIndex < students.length
                    ? _StudentCard(
                        palette: palette,
                        student: students[rightIndex],
                        onCycle: () => onCycle(students[rightIndex]),
                        onRemove: () => onRemove(students[rightIndex]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RosterList extends StatelessWidget {
  const _RosterList({
    required this.palette,
    required this.controller,
    required this.students,
    required this.onCycle,
    required this.onRemove,
  });

  final PulsePalette palette;
  final ScrollController controller;
  final List<Student> students;
  final ValueChanged<Student> onCycle;
  final ValueChanged<Student> onRemove;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(Campus.s16, 2, Campus.s16, Campus.s12),
      itemCount: students.length,
      separatorBuilder: (_, _) => const SizedBox(height: Campus.s8),
      itemBuilder: (context, index) {
        final student = students[index];
        return _StudentCard(
          palette: palette,
          student: student,
          layout: _StudentLayout.list,
          onCycle: () => onCycle(student),
          onRemove: () => onRemove(student),
        );
      },
    );
  }
}

enum _StudentLayout { grid, list }

/// One student card: status-colored border + 3px left accent strip, subtle
/// status glow, circular gradient avatar, status badge (icon + text), and
/// explicit trash remove button.
class _StudentCard extends StatelessWidget {
  const _StudentCard({
    required this.palette,
    required this.student,
    required this.onCycle,
    required this.onRemove,
    this.layout = _StudentLayout.grid,
  });

  final PulsePalette palette;
  final Student student;
  final VoidCallback onCycle;
  final VoidCallback onRemove;
  final _StudentLayout layout;

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.of(context).disableAnimations;
    final role = palette.roleFor(student.status);
    final radius = layout == _StudentLayout.grid
        ? Campus.radiusTile
        : Campus.radiusRow;

    return Semantics(
      button: true,
      label:
          '${student.name}, ${student.status.label}. Toca para cambiar el '
          'estado.',
      child: AnimatedContainer(
        duration: instant ? Duration.zero : Campus.state,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            if (palette.isDark)
              BoxShadow(
                color: role.glow.withValues(alpha: 0.28),
                blurRadius: 18,
                spreadRadius: -10,
                offset: const Offset(0, 8),
              )
            else
              BoxShadow(
                color: palette.ink.withValues(alpha: 0.06),
                blurRadius: 8,
                spreadRadius: -4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Material(
          color: palette.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: role.border),
          ),
          child: InkWell(
            onTap: onCycle,
            splashColor: role.badgeBg,
            highlightColor: palette.surface2.withValues(alpha: 0.4),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AnimatedContainer(
                    duration: instant ? Duration.zero : Campus.state,
                    width: 3,
                    color: role.border,
                  ),
                  Expanded(
                    child: layout == _StudentLayout.grid
                        ? _gridBody(role, instant)
                        : _listBody(role, instant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gridBody(StatusVisual role, bool instant) {
    return Stack(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 74),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _Avatar(role: role, name: student.name),
                    const SizedBox(width: Campus.s6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _StatusTag(
                          role: role,
                          student: student,
                          instant: instant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Campus.s6),
                Padding(
                  padding: const EdgeInsets.only(right: 28),
                  child: Text(
                    student.name,
                    style: TextStyle(
                      fontFamily: Campus.sans,
                      fontSize: 13,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.1,
                      color: palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: Campus.s4,
          bottom: Campus.s4,
          child: _DeleteButton(
            palette: palette,
            name: student.name,
            size: 30,
            onPressed: onRemove,
          ),
        ),
      ],
    );
  }

  Widget _listBody(StatusVisual role, bool instant) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 8, 7, 8),
        child: Row(
          children: [
            _Avatar(role: role, name: student.name),
            const SizedBox(width: Campus.s10),
            Expanded(
              child: Text(
                student.name,
                style: TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 13.5,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                  color: palette.ink,
                ),
              ),
            ),
            const SizedBox(width: Campus.s8),
            Flexible(
              child: _StatusTag(role: role, student: student, instant: instant),
            ),
            const SizedBox(width: Campus.s4),
            _DeleteButton(
              palette: palette,
              name: student.name,
              size: 32,
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.role, required this.name});

  final StatusVisual role;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [role.avatarStart, role.avatarEnd],
        ),
      ),
      child: Text(
        studentInitials(name),
        style: TextStyle(
          fontFamily: Campus.sans,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
          color: role.avatarInk,
        ),
      ),
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({
    required this.role,
    required this.student,
    required this.instant,
  });

  final StatusVisual role;
  final Student student;
  final bool instant;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: instant ? Duration.zero : Campus.state,
      child: Container(
        key: ValueKey(student.status),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: role.badgeBg,
          borderRadius: BorderRadius.circular(Campus.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_stateIcon(student.status), size: 10, color: role.badgeInk),
            const SizedBox(width: Campus.s4),
            Flexible(
              child: Text(
                student.status.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.05,
                  color: role.badgeInk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({
    required this.palette,
    required this.name,
    required this.size,
    required this.onPressed,
  });

  final PulsePalette palette;
  final String name;
  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Eliminar a $name',
      iconSize: 14,
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.delete_outline_rounded),
      style: IconButton.styleFrom(
        fixedSize: Size(size, size),
        minimumSize: Size(size, size),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: palette.ink3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

/// Bottom pill dock matching `.dock` in `02-aula-nocturna.html`: gradient pill
/// `Todos presentes` + secondary pill `Reiniciar`.
class _ActionBar extends StatelessWidget {
  const _ActionBar({
    required this.palette,
    required this.enabled,
    required this.onMarkAll,
    required this.onReset,
  });

  final PulsePalette palette;
  final bool enabled;
  final VoidCallback onMarkAll;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(Campus.s16, 10, Campus.s16, 13),
      decoration: BoxDecoration(
        color: palette.isDark ? null : palette.surface,
        gradient: palette.isDark
            ? const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xFF0A1120), Color(0xE60A1120)],
                stops: [0.45, 1.0],
              )
            : null,
        border: Border(top: BorderSide(color: palette.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AllPresentPill(
              palette: palette,
              enabled: enabled,
              onPressed: onMarkAll,
            ),
          ),
          const SizedBox(width: Campus.s8),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: enabled ? onReset : null,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                backgroundColor: palette.isDark
                    ? palette.surface2
                    : palette.surface,
                foregroundColor: palette.isDark ? palette.ink2 : palette.ink,
                disabledForegroundColor: palette.ink3,
                side: BorderSide(color: palette.lineStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Campus.radiusPill),
                ),
                textStyle: TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: palette.isDark ? palette.ink2 : palette.ink,
                ),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Reiniciar'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllPresentPill extends StatelessWidget {
  const _AllPresentPill({
    required this.palette,
    required this.enabled,
    required this.onPressed,
  });

  final PulsePalette palette;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final gradient = enabled && palette.isDark
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.accentBright, palette.presentRole.main],
          )
        : null;
    final background = !enabled
        ? palette.line
        : palette.isDark
        ? null
        : palette.accent;
    final foreground = !enabled
        ? palette.ink3
        : palette.isDark
        ? const Color(0xFF04231A)
        : palette.primaryInk;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        gradient: gradient,
        borderRadius: BorderRadius.circular(Campus.radiusPill),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color:
                      (palette.isDark ? palette.accentBright : palette.accent)
                          .withValues(alpha: palette.isDark ? 0.36 : 0.32),
                  blurRadius: 24,
                  spreadRadius: -12,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(Campus.radiusPill),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Campus.s16),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Todos presentes',
                    style: TextStyle(
                      fontFamily: Campus.sans,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.07,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyRoster extends StatelessWidget {
  const _EmptyRoster({required this.palette, required this.onAdd});

  final PulsePalette palette;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Campus.s16,
                Campus.s4,
                Campus.s16,
                Campus.s16,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: Campus.s16,
                  vertical: Campus.s24,
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border.all(color: palette.lineStrong),
                  borderRadius: BorderRadius.circular(Campus.radiusTile),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'La lista está vacía',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Campus.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: palette.ink,
                      ),
                    ),
                    const SizedBox(height: Campus.s6),
                    Text(
                      'Agrega un alumno con + o usa Deshacer para recuperarlo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Campus.sans,
                        fontSize: 12,
                        height: 1.45,
                        color: palette.ink3,
                      ),
                    ),
                    const SizedBox(height: Campus.s14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: OutlinedButton(
                        onPressed: onAdd,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Campus.s16,
                          ),
                          backgroundColor: palette.surface2,
                          foregroundColor: palette.ink,
                          side: BorderSide(color: palette.lineStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              Campus.radiusPill,
                            ),
                          ),
                          textStyle: TextStyle(
                            fontFamily: Campus.sans,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: palette.ink,
                          ),
                        ),
                        child: const Text('Agregar alumno'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.palette, required this.message});

  final PulsePalette palette;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Campus.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 32,
              color: palette.absentRole.main,
            ),
            const SizedBox(height: Campus.s12),
            Text(
              'No se pudo cargar la lista',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: Campus.sans,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: Campus.s4),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: Campus.sans,
                fontSize: 12,
                color: palette.ink3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
