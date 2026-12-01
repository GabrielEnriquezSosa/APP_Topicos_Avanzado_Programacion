import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/screens/attendance_screen.dart';
import 'presentation/theme/campus_theme.dart';

void main() => runApp(const ProviderScope(child: PresenteApp()));

class PresenteApp extends StatelessWidget {
  const PresenteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Presente',
      debugShowCheckedModeBanner: false,
      theme: campusTheme(),
      home: const AttendanceScreen(),
    );
  }
}
