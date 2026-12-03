import 'package:flutter/foundation.dart';
import '../../data/models/connection_state.dart';
import '../../data/models/server.dart';
import '../../data/services/vpn_service.dart';
import '../../data/repositories/server_repository.dart';

class VpnProvider extends ChangeNotifier {
  final VpnService _vpnService;
  VpnConnectionState _state = const VpnConnectionState();
  
  VpnServer? _activeServer;
  bool _isAutoConnecting = false;
  String _autoConnectStage = '';
  int _autoConnectPercent = 0;

  VpnProvider(this._vpnService) {
    _vpnService.stateStream.listen((s) {
      _state = s;
      if (s.status == VpnConnectionStatus.disconnected) {
        _activeServer = null;
      }
      notifyListeners();
    });
  }

  VpnConnectionState get state => _state;
  VpnServer? get activeServer => _activeServer;
  
  bool get isConnected => _state.status == VpnConnectionStatus.connected;
  bool get isBusy => _state.status == VpnConnectionStatus.connecting || _state.status == VpnConnectionStatus.disconnecting;
  
  bool get isAutoConnecting => _isAutoConnecting;
  String get autoConnectStage => _autoConnectStage;
  int get autoConnectPercent => _autoConnectPercent;

  Future<void> connect(VpnServer server) async {
    _activeServer = server;
    await _vpnService.connect(server);
    notifyListeners();
  }

  Future<void> disconnect() async {
    await _vpnService.disconnect();
    _activeServer = null;
    notifyListeners();
  }

  /// شروع فرآیند اتصال با استفاده از موتور هوشمند
  Future<void> startAutoConnect() async {
    if (isConnected || _isAutoConnecting) return;

    _isAutoConnecting = true;
    _autoConnectStage = 'هوش مصنوعی در حال آنالیز سرورها...';
    _autoConnectPercent = 10;
    notifyListeners();

    try {
      // دریافت لیست سرورها از دیتابیس
      final servers = await ServerRepository().loadServers();
      
      if (servers.isEmpty) {
        _autoConnectStage = 'هیچ سروری برای اتصال یافت نشد';
        _isAutoConnecting = false;
        notifyListeners();
        return;
      }

      _autoConnectPercent = 50;
      notifyListeners();

      // استفاده از متد اتصال هوشمند
      final bestServer = await _vpnService.connectSmart(servers);
      
      if (bestServer != null) {
        _activeServer = bestServer;
        _autoConnectStage = 'اتصال هوشمند برقرار شد';
        _autoConnectPercent = 100;
      } else {
        _autoConnectStage = 'هیچ سرور مناسبی یافت نشد';
      }
    } catch (e) {
      _autoConnectStage = 'خطا در اتصال هوشمند';
    } finally {
      _isAutoConnecting = false;
      notifyListeners();
    }
  }
}
