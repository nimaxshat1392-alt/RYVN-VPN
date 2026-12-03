import 'dart:async';
import 'package:flutter_vless/flutter_vless.dart';
import '../../core/logger.dart';
import '../models/server.dart';
import '../models/connection_state.dart';

/// سرویس اصلی مدیریت اتصال VPN از طریق flutter_vless
class VpnService {
  FlutterVless? _vless;
  VpnConnectionState _state = const VpnConnectionState();
  final _stateController = StreamController<VpnConnectionState>.broadcast();

  Stream<VpnConnectionState> get stateStream => _stateController.stream;
  VpnConnectionState get currentState => _state;

  Future<void> initialize() async {
    try {
      _vless = FlutterVless(
        onStatusChanged: (status) {
          RyvnLogger.info('VPN status: ${status.state}');
          _mapStatus(status);
        },
      );
      RyvnLogger.info('VpnService initialized');
    } catch (e, st) {
      RyvnLogger.error('Failed to init VpnService', error: e, stack: st);
    }
  }

  Future<bool> connect(VpnServer server) async {
    if (_vless == null) await initialize();
    _emit(_state.copyWith(
      status: VpnConnectionStatus.connecting,
      serverId: server.id,
      errorMessage: null,
    ));
    try {
      final shareLink = server.toShareLink();
      final parsed = FlutterVless.parse(shareLink);
      if (parsed == null) throw Exception('Invalid share link');

      final config = parsed.toXrayConfig();
      await _vless!.start(
        config: config,
        mode: VpnMode.vpn,
        blockedApps: const [],
      );
      RyvnLogger.info('VPN connecting to ${server.name}');
      return true;
    } catch (e, st) {
      RyvnLogger.error('Connect failed', error: e, stack: st);
      _emit(_state.copyWith(
        status: VpnConnectionStatus.error,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  Future<void> disconnect() async {
    _emit(_state.copyWith(status: VpnConnectionStatus.disconnecting));
    try {
      await _vless?.stop();
      _emit(const VpnConnectionState());
    } catch (e, st) {
      RyvnLogger.error('Disconnect failed', error: e, stack: st);
    }
  }

  void _mapStatus(dynamic status) {
    final s = status.state.toString().toLowerCase();
    if (s.contains('connected')) {
      _emit(_state.copyWith(status: VpnConnectionStatus.connected));
    } else if (s.contains('disconnected')) {
      _emit(const VpnConnectionState());
    } else if (s.contains('connecting')) {
      _emit(_state.copyWith(status: VpnConnectionStatus.connecting));
    }
  }

  void _emit(VpnConnectionState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  void dispose() {
    _stateController.close();
    _vless?.stop();
  }
}
