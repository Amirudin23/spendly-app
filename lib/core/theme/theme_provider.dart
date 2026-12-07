import 'package:material_ui/material_ui.dart';

import '../data/theme_repository.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider({required ThemeRepository repository})
    : _repository = repository,
      _themeMode = repository.getThemeMode();

  final ThemeRepository _repository;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setDarkMode(bool isDark) async {
    final nextMode = isDark ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == nextMode) return;
    final previousMode = _themeMode;
    _themeMode = nextMode;
    notifyListeners();

    try {
      await _repository.saveThemeMode(nextMode);
    } catch (_) {
      if (_themeMode != nextMode) return;
      _themeMode = previousMode;
      notifyListeners();
    }
  }
}
