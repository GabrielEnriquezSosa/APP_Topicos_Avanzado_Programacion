import 'package:flutter/material.dart';

import '../theme/campus_theme.dart';

/// Returns the trimmed name, or null when the teacher dismisses the sheet.
/// Validation happens on submit, not on every keystroke.
Future<String?> showAddStudentSheet(BuildContext context) {
  final palette = PulsePalette.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: palette.surface3,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(Campus.radiusSheet),
      ),
      side: BorderSide(color: palette.lineStrong),
    ),
    builder: (_) => const _AddStudentSheet(),
  );
}

class _AddStudentSheet extends StatefulWidget {
  const _AddStudentSheet();

  @override
  State<_AddStudentSheet> createState() => _AddStudentSheetState();
}

class _AddStudentSheetState extends State<_AddStudentSheet> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Escribe un nombre');
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final palette = PulsePalette.of(context);
    final confirmBg = palette.isDark ? palette.accentBright : palette.accent;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          left: Campus.s18,
          right: Campus.s18,
          top: Campus.s10,
          bottom: MediaQuery.viewInsetsOf(context).bottom + Campus.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.ink3.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: Campus.s14),
            Text(
              'Agregar alumno',
              style: TextStyle(
                fontFamily: Campus.sans,
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.32,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Se sumará al grupo ${Campus.groupLabel} en este dispositivo.',
              style: TextStyle(
                fontFamily: Campus.sans,
                fontSize: 12,
                height: 1.5,
                color: palette.ink3,
              ),
            ),
            const SizedBox(height: Campus.s16),
            Text(
              'NOMBRE Y APELLIDO',
              style: TextStyle(
                fontFamily: Campus.sans,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.66,
                color: palette.ink2,
              ),
            ),
            const SizedBox(height: Campus.s6),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: TextStyle(
                fontFamily: Campus.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
                color: palette.ink,
              ),
              cursorColor: palette.accentBright,
              decoration: InputDecoration(
                hintText: 'Ej. Mariana Cortés',
                hintStyle: TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: palette.isDark
                      ? const Color(0xFF7C8BA1)
                      : const Color(0xFF64748B),
                ),
                errorText: _error,
                filled: true,
                fillColor: palette.inputFill,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: Campus.s14,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Campus.radiusRow),
                  borderSide: BorderSide(color: palette.lineStrong),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Campus.radiusRow),
                  borderSide: BorderSide(color: palette.accent, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Campus.radiusRow),
                  borderSide: BorderSide(color: palette.absentRole.main),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Campus.radiusRow),
                  borderSide: BorderSide(
                    color: palette.absentRole.main,
                    width: 1.5,
                  ),
                ),
                errorStyle: TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: palette.absentRole.badgeInk,
                ),
              ),
            ),
            const SizedBox(height: Campus.s16),
            Row(
              children: [
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Campus.s18,
                      ),
                      backgroundColor: Colors.transparent,
                      foregroundColor: palette.ink2,
                      side: BorderSide(color: palette.lineStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Campus.radiusPill),
                      ),
                      textStyle: TextStyle(
                        fontFamily: Campus.sans,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.ink2,
                      ),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: Campus.s8),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: confirmBg,
                        foregroundColor: palette.primaryInk,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            Campus.radiusPill,
                          ),
                        ),
                        textStyle: TextStyle(
                          fontFamily: Campus.sans,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: palette.primaryInk,
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Agregar'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
