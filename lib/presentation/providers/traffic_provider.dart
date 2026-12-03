import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/traffic_stats.dart';
import '../../data/services/vpn_service.dart';
import '../../data/models/connection_state.dart';

class TrafficProvider extends ChangeNotifier {
  final VpnService _vpnService;
  
  final List<TrafficStats> _history = [];
  TrafficStats _current = TrafficStats.empty();
  Timer? _timer;

  int _lastTotalDownload = 0;
  int _lastTotalUpload = 0;

  TrafficProvider(this._vpnService);

  List<TrafficStats> get history => List.unmodifiable(_history);
  TrafficStats get current => _current;

  void startTracking() {
    _timer?.cancel();
    _lastTotalDownload = 0;
    _lastTotalUpload = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final state = _vpnService.currentState;
      
      if (state.status == VpnConnectionStatus.connected) {
        _calculateSpeed(state.downloadBytes, state.uploadBytes);
      } else if (state.status == VpnConnectionStatus.disconnected) {
        stopTracking();
      }
    });
  }

  void stopTracking() {
    _timer?.cancel();
    _timer = null;
    _current = TrafficStats.empty();
    _history.clear();
    notifyListeners();
  }

  void _calculateSpeed(int newTotalDown, int newTotalUp) {
    // اگر مقدار اولیه صفر بود (شروع اتصال)، ست می‌کنیم تا سرعت منفی نشود
    if (_lastTotalDownload == 0 && _lastTotalUpload == 0) {
      _lastTotalDownload = newTotalDown;
      _lastTotalUpload = newTotalUp;
      return;
    }

    final deltaDown = newTotalDown - _lastTotalDownload;
    final deltaUp = newTotalUp - _lastTotalUpload;

    final downKbps = (deltaDown / 1024);
    final upKbps = (deltaUp / 1024);

    _lastTotalDownload = newTotalDown;
    _lastTotalUpload = newTotalUp;

    _current = TrafficStats(
      timestamp: DateTime.now(),
      downloadSpeedKbps: downKbps < 0 ? 0 : downKbps,
      uploadSpeedKbps: upKbps < 0 ? 0 : upKbps,
      totalDownloadBytes: newTotalDown,
      totalUploadBytes: newTotalUp,
    );

    _history.add(_current);
    if (_history.length > 30) {
      _history.removeAt(0);
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
