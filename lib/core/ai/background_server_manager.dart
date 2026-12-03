import 'dart:async';
import 'package:flutter_vless/flutter_vless.dart';
import '../../data/models/server.dart';
import '../../data/repositories/server_repository.dart';
import '../logger.dart';

class BackgroundServerManager {
  final FlutterVless _vless;
  final ServerRepository _repository;
  Timer? _maintenanceTimer;

  BackgroundServerManager(this._vless, this._repository);

  /// شروع فرآیند نگهداری در پس‌زمینه (مثلاً هر ۱۰ دقیقه)
  void startMaintenance() {
    _maintenanceTimer?.cancel();
    _maintenanceTimer = Timer.periodic(const Duration(minutes: 10), (_) async {
      await _cleanupAndUpdateServers();
    });
  }

  void stopMaintenance() {
    _maintenanceTimer?.cancel();
    _maintenanceTimer = null;
  }

  Future<void> _cleanupAndUpdateServers() async {
    RyvnLogger.info('AI Maintenance: Cleaning up server list...');
    
    final servers = await _repository.loadServers();
    if (servers.isEmpty) return;

    final List<VpnServer> healthyServers = [];

    for (final server in servers) {
      try {
        final parsed = FlutterVless.parse(server.toShareLink());
        if (parsed == null) continue;

        // تست پینگ
        final latency = await _vless.getServerDelay(
          config: parsed.getFullConfiguration(),
          url: 'https://www.google.com/generate_204',
        );

        // اگر پینگ زیر ۲۰۰۰ میلی‌ثانیه بود، سرور را نگه‌دار
        if (latency > 0 && latency < 2000) {
          healthyServers.add(server);
        }
      } catch (_) {
        // سرور خراب است، نادیده گرفته می‌شود
      }
    }

    if (healthyServers.length != servers.length) {
      RyvnLogger.info('AI Maintenance: Removed ${servers.length - healthyServers.length} dead servers.');
      await _repository.saveServers(healthyServers);
    } else {
      RyvnLogger.info('AI Maintenance: All servers are healthy.');
    }
  }
}
