import 'package:flutter/material.dart';
import '../../data/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository;
  bool _autoConnect = true;
  ThemeMode _themeMode = ThemeMode.dark;

  SettingsProvider(this._repository);

  bool get autoConnect => _autoConnect;
  ThemeMode get themeMode => _themeMode;

  Future<void> loadSettings() async {
    _autoConnect = await _repository.getAutoConnect();
    final theme = await _repository.getThemeMode();
    _themeMode = theme == 'light' ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  Future<void> toggleAutoConnect(bool value) async {
    _autoConnect = value;
    await _repository.setAutoConnect(value);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _repository.setThemeMode(mode == ThemeMode.light ? 'light' : 'dark');
    notifyListeners();
  }
}
