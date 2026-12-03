import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  Future<bool> getAutoConnect() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('ryvn_auto_connect') ?? true;
  }

  Future<void> setAutoConnect(bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('ryvn_auto_connect', value);
  }

  Future<String> getThemeMode() async {
    final p = await SharedPreferences.getInstance();
    return p.getString('ryvn_theme_mode') ?? 'dark';
  }

  Future<void> setThemeMode(String mode) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('ryvn_theme_mode', mode);
  }
}
