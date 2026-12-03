import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';
import '../models/server.dart';
import '../services/secure_storage_service.dart';

class ServerRepository {
  final SecureStorageService _secureStorage;

  ServerRepository({SecureStorageService? secureStorage})
      : _secureStorage = secureStorage ?? SecureStorageService();

  Future<List<VpnServer>> loadServers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.keyServers);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    final servers = list.map((e) => VpnServer.fromJson(e)).toList();

    // بازگرداندن UUID امن به هر سرور
    for (var i = 0; i < servers.length; i++) {
      final secureUuid = await _secureStorage.readUuid(servers[i].id);
      if (secureUuid != null) {
        servers[i] = servers[i].copyWith(uuid: secureUuid); // نیاز به افزودن uuid به copyWith
      }
    }
    return servers;
  }

  Future<void> saveServers(List<VpnServer> servers) async {
    // ۱. ذخیره امن UUIDها
    for (final s in servers) {
      await _secureStorage.saveUuid(s.id, s.uuid);
    }
    // ۲. ذخیره بقیه اطلاعات در SharedPreferences (بدون UUID)
    final prefs = await SharedPreferences.getInstance();
    final sanitized = servers.map((s) => s.copyWith(uuid: '')).toList();
    final raw = jsonEncode(sanitized.map((s) => s.toJson()).toList());
    await prefs.setString(AppConstants.keyServers, raw);
  }

  // ... (addServer و removeServer مشابه قبل، با فراخوانی saveServers)
}
