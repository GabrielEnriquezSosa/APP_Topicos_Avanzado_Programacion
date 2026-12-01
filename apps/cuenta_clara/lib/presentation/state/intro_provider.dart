import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the cover screen is still up. This is presentation state only —
/// NOT part of the session state machine (D15): no domain code, session
/// provider or persistence ever reads it.
final showIntroProvider = StateProvider<bool>((ref) => true);
