import 'package:flutter/foundation.dart';
import '../../data/models/connection_state.dart';
import '../../data/models/server.dart';
import '../../data/services/vpn_service.dart';
import '../../data/services/subscription_service.dart';
import '../../domain/usecases/auto_connect_usecase.dart';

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

  Future<void> startAutoConnect() async {
    if (isConnected || _isAutoConnecting) return;

    _isAutoConnecting = true;
    _autoConnectStage = 'شروع اتصال خودکار...';
    _autoConnectPercent = 0;
    notifyListeners();

    try {
      if (_vpnService.vless == null) await _vpnService.initialize();

      final usecase = AutoConnectUseCase(
        subscriptionService: SubscriptionService(),
        vless: _vpnService.vless!,
      );

      final server = await usecase.execute(
        onProgress: (stage, percent) {
          _autoConnectStage = stage;
          _autoConnectPercent = percent;
          notifyListeners();
        },
      );
      
      if (server != null) {
        _activeServer = server;
      }
    } finally {
      _isAutoConnecting = false;
      notifyListeners();
    }
  }
}
