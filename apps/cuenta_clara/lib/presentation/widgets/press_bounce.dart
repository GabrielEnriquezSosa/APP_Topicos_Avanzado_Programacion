import 'package:flutter/material.dart';

import '../theme/kids_theme.dart';

/// Touch feedback for small hands: the widget scales down while the finger is
/// down and springs back on release. The animation is skipped entirely when
/// the system disables motion.
class PressBounce extends StatefulWidget {
  const PressBounce({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.94,
    this.label,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final String? label;

  @override
  State<PressBounce> createState() => _PressBounceState();
}

class _PressBounceState extends State<PressBounce> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final reduce = MediaQuery.of(context).disableAnimations;
    final scale = _pressed && enabled && !reduce ? widget.pressedScale : 1.0;

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: scale,
        duration: reduce ? Duration.zero : Kids.micro,
        curve: Curves.easeOut,
        child: Semantics(
          button: true,
          enabled: enabled,
          label: widget.label,
          child: widget.child,
        ),
      ),
    );
  }
}
