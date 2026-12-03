import 'package:flutter/foundation.dart';
import '../../data/models/connection_state.dart';
import '../../data/models/server.dart';
import '../../data/services/vpn_service.dart';

/// Provider اصلی برای مدیریت وضعیت VPN
class VpnProvider extends ChangeNotifier {
  final VpnService _vpnService;
  VpnConnectionState _state = const VpnConnectionState();
  VpnServer? _activeServer;

  VpnProvider(this._vpnService) {
    _vpnService.stateStream.listen((s) {
      _state = s;
      notifyListeners();
    });
  }

  VpnConnectionState get state => _state;
  VpnServer? get activeServer => _activeServer;
  bool get isConnected => _state.status == VpnConnectionStatus.connected;
  bool get isBusy =>
      _state.status == VpnConnectionStatus.connecting ||
      _state.status == VpnConnectionStatus.disconnecting;

  Future<void> connect(VpnServer server) async {
    _activeServer = server;
    notifyListeners();
    await _vpnService.connect(server);
  }

  Future<void> disconnect() async {
    await _vpnService.disconnect();
    _activeServer = null;
    notifyListeners();
  }

  Future<void> toggle(VpnServer? server) async {
    if (isConnected || isBusy) {
      await disconnect();
    } else if (server != null) {
      await connect(server);
    }
  }
}
