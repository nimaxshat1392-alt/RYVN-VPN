import 'dart:async';
import 'package:flutter_vless/flutter_vless.dart';
import '../../core/logger.dart';
import '../../core/ai/smart_connector.dart';
import '../../core/ai/background_server_manager.dart';
import '../models/server.dart';
import '../models/connection_state.dart';
import '../repositories/server_repository.dart';

class VpnService {
  FlutterVless? vless;
  VpnConnectionState _state = const VpnConnectionState();
  final _stateController = StreamController<VpnConnectionState>.broadcast();
  
  SmartConnector? _smartConnector;
  BackgroundServerManager? _bgManager;

  Stream<VpnConnectionState> get stateStream => _stateController.stream;
  VpnConnectionState get currentState => _state;

  Future<void> initialize() async {
    try {
      vless = FlutterVless(
        options: const VlessOptions(
          reconnect: ReconnectOptions(
            enabled: true,
            initialDelay: Duration(seconds: 1),
            maxDelay: Duration(seconds: 10),
            maxAttempts: 0,
          ),
        ),
        onStatusChanged: (status) {
          final s = status.state.toString().toLowerCase();
          if (s.contains('connected')) _emit(_state.copyWith(status: VpnConnectionStatus.connected));
          if (s.contains('disconnected')) _emit(const VpnConnectionState());
          if (s.contains('connecting')) _emit(_state.copyWith(status: VpnConnectionStatus.connecting));
        },
      );
      
      await vless!.initializeVless(
        providerBundleIdentifier: 'com.ryvn.vpn.tunnel',
        groupIdentifier: 'group.com.ryvn.vpn',
      );

      // راه‌اندازی سیستم هوشمند
      _smartConnector = SmartConnector(vless!);
      _bgManager = BackgroundServerManager(vless!, ServerRepository());
      _bgManager!.startMaintenance(); // شروع پاکسازی خودکار در پس‌زمینه
      
    } catch (e, st) {
      RyvnLogger.error('VpnService init failed', error: e, stack: st);
    }
  }

  Future<bool> connect(VpnServer server) async {
    if (vless == null) await initialize();
    _emit(_state.copyWith(status: VpnConnectionStatus.connecting));
    
    try {
      final parsed = FlutterVless.parse(server.toShareLink());
      if (parsed == null) throw Exception('Invalid share link');

      await vless!.startVless(
        remark: parsed.remark,
        config: parsed.getFullConfiguration(),
      );
      return true;
    } catch (e, st) {
      RyvnLogger.error('Connect failed', error: e, stack: st);
      _emit(_state.copyWith(status: VpnConnectionStatus.error, errorMessage: e.toString()));
      return false;
    }
  }

  /// متد اتصال هوشمند (انتخاب بهترین سرور با هوش مصنوعی/الگوریتم)
  Future<VpnServer?> connectSmart(List<VpnServer> servers) async {
    if (vless == null) await initialize();
    if (_smartConnector == null) return null;
    
    _emit(_state.copyWith(status: VpnConnectionStatus.connecting));
    
    try {
      final bestServer = await _smartConnector!.connectBest(servers);
      if (bestServer != null) {
        _emit(_state.copyWith(status: VpnConnectionStatus.connected));
        return bestServer;
      } else {
        _emit(_state.copyWith(status: VpnConnectionStatus.disconnected));
        return null;
      }
    } catch (e) {
      RyvnLogger.error('Smart connect failed: $e');
      _emit(_state.copyWith(status: VpnConnectionStatus.error, errorMessage: e.toString()));
      return null;
    }
  }

  Future<void> disconnect() async {
    _emit(_state.copyWith(status: VpnConnectionStatus.disconnecting));
    try {
      await vless?.stopVless();
      _emit(const VpnConnectionState());
    } catch (e) {
      RyvnLogger.error('Disconnect failed: $e');
    }
  }

  void _emit(VpnConnectionState newState) {
    _state = newState;
    _stateController.add(newState);
  }
}
