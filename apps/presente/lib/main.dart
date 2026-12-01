import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/screens/attendance_screen.dart';
import 'presentation/screens/cover_screen.dart';
import 'presentation/state/intro_provider.dart';
import 'presentation/theme/campus_theme.dart';

void main() => runApp(const ProviderScope(child: PresenteApp()));

class PresenteApp extends ConsumerWidget {
  const PresenteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showIntro = ref.watch(showIntroProvider);
    return MaterialApp(
      title: 'Presente',
      debugShowCheckedModeBanner: false,
      theme: campusTheme(),
      home: showIntro ? const CoverScreen() : const AttendanceScreen(),
    );
  }
}
