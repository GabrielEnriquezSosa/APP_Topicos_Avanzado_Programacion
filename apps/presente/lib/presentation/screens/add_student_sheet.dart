import 'package:flutter/material.dart';

import '../theme/campus_theme.dart';

/// Returns the trimmed name, or null when the teacher dismisses the sheet.
/// Validation happens on submit, not on every keystroke: scolding someone while
/// they are still typing is a bad pattern.
Future<String?> showAddStudentSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Campus.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(Campus.radiusSheet),
      ),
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
    return Padding(
      padding: EdgeInsets.only(
        left: Campus.s24,
        right: Campus.s24,
        top: Campus.s12,
        bottom: MediaQuery.of(context).viewInsets.bottom + Campus.s24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Campus.rule,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: Campus.s16),
          Container(height: 1, color: Campus.brass.withValues(alpha: 0.4)),
          const SizedBox(height: Campus.s24),
          Text('NUEVO ALUMNO', style: label()),
          const SizedBox(height: Campus.s4),
          Text(
            'Agregar alumno',
            style: displayStyle(size: 24, color: Campus.navy),
          ),
          const SizedBox(height: Campus.s4),
          Text(
            'Se guarda en este dispositivo.',
            style: TextStyle(fontSize: 12, color: Campus.inkSoft),
          ),
          const SizedBox(height: Campus.s24),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: const TextStyle(
              fontSize: 16,
              color: Campus.ink,
              fontFamily: Campus.sans,
            ),
            cursorColor: Campus.burgundy,
            decoration: InputDecoration(
              hintText: 'Nombre y apellido',
              hintStyle: const TextStyle(color: Campus.inkSoft, fontSize: 16),
              errorText: _error,
              filled: true,
              fillColor: Campus.paper,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: Campus.s16,
                vertical: Campus.s16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Campus.radiusCard),
                borderSide: const BorderSide(color: Campus.rule),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Campus.radiusCard),
                borderSide: const BorderSide(
                  color: Campus.burgundy,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Campus.radiusCard),
                borderSide: const BorderSide(color: Campus.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Campus.radiusCard),
                borderSide: const BorderSide(color: Campus.danger, width: 1.5),
              ),
              errorStyle: const TextStyle(
                color: Campus.danger,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: Campus.s24),
          SizedBox(
            height: 54,
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: Campus.burgundy,
                foregroundColor: Campus.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Campus.radiusCard),
                ),
                textStyle: const TextStyle(
                  fontFamily: Campus.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Agregar'),
            ),
          ),
        ],
      ),
    );
  }
}
