import 'package:flutter/foundation.dart';
import '../../data/repositories/settings_repository.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository repository;
  bool _autoConnect = false;
  String _themeMode = 'system';

  SettingsProvider(this.repository);

  bool get autoConnect => _autoConnect;
  String get themeMode => _themeMode;

  Future<void> load() async {
    _autoConnect = await repository.getAutoConnect();
    _themeMode = await repository.getThemeMode();
    notifyListeners();
  }

  Future<void> setAutoConnect(bool value) async {
    _autoConnect = value;
    await repository.setAutoConnect(value);
    notifyListeners();
  }

  Future<void> setThemeMode(String mode) async {
    _themeMode = mode;
    await repository.setThemeMode(mode);
    notifyListeners();
  }
}
