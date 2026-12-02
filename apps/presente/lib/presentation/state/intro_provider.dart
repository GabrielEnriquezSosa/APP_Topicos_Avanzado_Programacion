import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences key for the persisted light/dark theme choice.
const String themeModePrefsKey = 'presente.theme_mode.v1';

/// Reads the persisted color theme mode before the first frame renders.
/// Defaults to Aula Nocturna (dark) when no preference has been saved yet.
Future<ThemeMode> loadSavedThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(themeModePrefsKey) == 'light'
      ? ThemeMode.light
      : ThemeMode.dark;
}

/// Optional preloaded theme mode supplied by `main()` so cold starts avoid a
/// dark-to-light flash. Tests that mount `ProviderScope` directly leave this
/// null and let [ThemeModeNotifier] hydrate asynchronously.
final initialThemeModeProvider = Provider<ThemeMode?>((ref) => null);

/// Layout mode for the attendance roster. Presentation state only.
enum RosterViewMode { grid, list }

/// Whether the institutional cover is still up. Presentation state only (D15):
/// not part of the attendance machine and never persisted.
final showIntroProvider = StateProvider<bool>((ref) => true);

/// Active color theme mode: Aula Nocturna (dark) by default, toggleable to
/// Campus Pulse (light) and persisted across app restarts.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  bool _userUpdated = false;
  bool _disposed = false;

  @override
  ThemeMode build() {
    _userUpdated = false;
    _disposed = false;
    ref.onDispose(() => _disposed = true);

    final preloaded = ref.watch(initialThemeModeProvider);
    if (preloaded != null) return preloaded;

    unawaited(_hydrate());
    return ThemeMode.dark;
  }

  Future<void> _hydrate() async {
    final saved = await loadSavedThemeMode();
    if (_disposed || _userUpdated) return;
    state = saved;
  }

  Future<void> toggle() async {
    _userUpdated = true;
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      themeModePrefsKey,
      next == ThemeMode.light ? 'light' : 'dark',
    );
  }
}

/// Active layout mode (2-column grid by default, toggleable to list).
final rosterViewModeProvider = StateProvider<RosterViewMode>(
  (ref) => RosterViewMode.grid,
);
