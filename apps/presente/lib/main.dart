import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/screens/attendance_screen.dart';
import 'presentation/theme/grafito.dart';

void main() => runApp(const ProviderScope(child: PresenteApp()));

class PresenteApp extends StatelessWidget {
  const PresenteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Presente',
      debugShowCheckedModeBanner: false,
      theme: grafitoTheme(),
      home: const AttendanceScreen(),
    );
  }
}
