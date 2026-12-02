import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/screens/attendance_screen.dart';
import 'presentation/screens/cover_screen.dart';
import 'presentation/state/intro_provider.dart';
import 'presentation/theme/campus_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final initialThemeMode = await loadSavedThemeMode();
  runApp(
    ProviderScope(
      overrides: [initialThemeModeProvider.overrideWithValue(initialThemeMode)],
      child: const PresenteApp(),
    ),
  );
}

class PresenteApp extends ConsumerWidget {
  const PresenteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showIntro = ref.watch(showIntroProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Asistec',
      debugShowCheckedModeBanner: false,
      theme: campusTheme(brightness: Brightness.light),
      darkTheme: campusTheme(brightness: Brightness.dark),
      themeMode: themeMode,
      home: showIntro ? const CoverScreen() : const AttendanceScreen(),
    );
  }
}
