import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';

class ThemeRepository {
  const ThemeRepository(this._box);

  static const _themeModeKey = 'theme_mode';
  final Box<dynamic> _box;

  ThemeMode getThemeMode() {
    return switch (_box.get(_themeModeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode themeMode) {
    final value = switch (themeMode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _box.put(_themeModeKey, value);
  }
}
