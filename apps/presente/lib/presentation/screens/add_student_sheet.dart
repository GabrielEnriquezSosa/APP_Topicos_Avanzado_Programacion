import 'package:flutter/material.dart';

import '../theme/grafito.dart';

/// Returns the trimmed name, or null when the teacher dismisses the sheet.
/// Validation happens on submit, not on every keystroke: scolding someone while
/// they are still typing is a bad pattern.
Future<String?> showAddStudentSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Grafito.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(Grafito.radiusSheet),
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
        left: Grafito.s24,
        right: Grafito.s24,
        top: Grafito.s12,
        bottom: MediaQuery.of(context).viewInsets.bottom + Grafito.s24,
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
                color: Grafito.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: Grafito.s24),
          Text(
            'Agregar alumno',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: Grafito.ink,
            ),
          ),
          const SizedBox(height: Grafito.s4),
          Text(
            'Se guarda en este dispositivo.',
            style: TextStyle(fontSize: 12, color: Grafito.inkMuted),
          ),
          const SizedBox(height: Grafito.s24),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: const TextStyle(fontSize: 16, color: Grafito.ink),
            cursorColor: Grafito.accent,
            decoration: InputDecoration(
              hintText: 'Nombre y apellido',
              hintStyle: const TextStyle(color: Grafito.inkFaint, fontSize: 16),
              errorText: _error,
              filled: true,
              fillColor: Grafito.canvas,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: Grafito.s16,
                vertical: Grafito.s16,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Grafito.radiusKey),
                borderSide: const BorderSide(color: Grafito.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Grafito.radiusKey),
                borderSide: const BorderSide(color: Grafito.accent, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Grafito.radiusKey),
                borderSide: const BorderSide(color: Grafito.danger),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(Grafito.radiusKey),
                borderSide: const BorderSide(color: Grafito.danger, width: 1.5),
              ),
              errorStyle: const TextStyle(
                color: Grafito.danger,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: Grafito.s24),
          SizedBox(
            height: 54,
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: Grafito.accent,
                foregroundColor: Grafito.accentInk,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Grafito.radiusKey),
                ),
                textStyle: const TextStyle(
                          fontFamily: Grafito.sans,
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
