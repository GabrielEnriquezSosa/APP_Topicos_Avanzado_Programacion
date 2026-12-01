import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the institutional cover is still up. Presentation state only (D15):
/// not part of the attendance machine and never persisted.
final showIntroProvider = StateProvider<bool>((ref) => true);
