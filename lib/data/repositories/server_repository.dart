import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';
import '../../core/logger.dart';
import '../models/server.dart';

/// ذخیره و بازیابی سرورها
class ServerRepository {
  Future<List<VpnServer>> loadServers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.keyServers);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => VpnServer.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      RyvnLogger.error('loadServers failed', error: e, stack: st);
      return [];
    }
  }

  Future<void> saveServers(List<VpnServer> servers) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(servers.map((s) => s.toJson()).toList());
      await prefs.setString(AppConstants.keyServers, raw);
    } catch (e, st) {
      RyvnLogger.error('saveServers failed', error: e, stack: st);
    }
  }

  Future<void> addServer(VpnServer server) async {
    final list = await loadServers();
    list.add(server);
    await saveServers(list);
  }

  Future<void> removeServer(String id) async {
    final list = await loadServers();
    list.removeWhere((s) => s.id == id);
    await saveServers(list);
  }
}
