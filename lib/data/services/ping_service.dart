import 'dart:async';
import 'dart:io';
import '../models/server.dart';

/// تست پینگ سرورها به‌صورت موازی
class PingService {
  Future<int?> ping(VpnServer server, {Duration timeout = const Duration(seconds: 3)}) async {
    final sw = Stopwatch()..start();
    try {
      final socket = await Socket.connect(server.address, server.port, timeout: timeout);
      socket.destroy();
      sw.stop();
      return sw.elapsedMilliseconds;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, int?>> pingAll(List<VpnServer> servers) async {
    final results = <String, int?>{};
    await Future.wait(servers.map((s) async {
      results[s.id] = await ping(s);
    }));
    return results;
  }
}
