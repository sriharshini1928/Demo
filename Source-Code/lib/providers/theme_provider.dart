import 'package:material_ui/material_ui.dart';

import '../services/local_storage_service.dart';

/// Persists Light / Dark / System Material 3 theme mode preference.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage);

  final LocalStorageService _storage;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> load() async {
    final raw = await _storage.readString(LocalStorageService.themeModeKey);
    switch (raw) {
      case 'light':
        _themeMode = ThemeMode.light;
      case 'dark':
        _themeMode = ThemeMode.dark;
      default:
        _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.writeString(LocalStorageService.themeModeKey, mode.name);
  }
}
