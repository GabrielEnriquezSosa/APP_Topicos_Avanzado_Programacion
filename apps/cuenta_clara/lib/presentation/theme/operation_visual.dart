import 'package:flutter/material.dart';

import '../../domain/session.dart';
import 'kids_theme.dart';

/// One place that maps a math operation to its colour, so the setup cards and
/// the mascot can never drift apart. The pairing is the same one the launcher
/// icon uses for its `+ − × ÷` grid.
extension OperationVisual on Operation {
  Color get tint => switch (this) {
    Operation.add => Kids.sun,
    Operation.subtract => Kids.coral,
    Operation.multiply => Kids.grass,
    Operation.divide => Kids.grape,
  };
}
