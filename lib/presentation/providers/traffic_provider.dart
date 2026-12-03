import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../data/models/traffic_stats.dart';

class TrafficProvider extends ChangeNotifier {
  final List<TrafficStats> _history = [];
  TrafficStats _current = TrafficStats.empty();
  Timer? _timer;

  // برای محاسبه سرعت، به مقادیر قبلی بایت‌ها نیاز داریم
  int _lastTotalDownload = 0;
  int _lastTotalUpload = 0;

  List<TrafficStats> get history => List.unmodifiable(_history);
  TrafficStats get current => _current;

  /// شروع دریافت آمار (هر ثانیه یکبار)
  void startTracking() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _fetchStats();
    });
  }

  /// توقف دریافت آمار
  void stopTracking() {
    _timer?.cancel();
    _timer = null;
    _current = TrafficStats.empty();
    _history.clear();
    notifyListeners();
  }

  /// این متد در نسخه نهایی به VpnService یا flutter_vless متصل می‌شود
  /// برای تست، مقادیر رندوم تولید می‌کند.
  void _fetchStats() {
    // ⚠️ در نسخه نهایی، مقادیر زیر را از vpnService.state.downloadBytes بگیرید
    // مثال: final newTotalDown = vpnService.currentState.downloadBytes;
    
    // شبیه‌سازی داده (برای تست UI):
    final newTotalDown = _lastTotalDownload + (1000 + DateTime.now().millisecond * 15); 
    final newTotalUp = _lastTotalUpload + (200 + DateTime.now().millisecond * 3);

    // محاسبه سرعت لحظه‌ای (بایت بر ثانیه -> کیلوبایت بر ثانیه)
    final deltaDown = newTotalDown - _lastTotalDownload;
    final deltaUp = newTotalUp - _lastTotalUpload;

    final downKbps = (deltaDown / 1024);
    final upKbps = (deltaUp / 1024);

    _lastTotalDownload = newTotalDown;
    _lastTotalUpload = newTotalUp;

    _current = TrafficStats(
      timestamp: DateTime.now(),
      downloadSpeedKbps: downKbps,
      uploadSpeedKbps: upKbps,
      totalDownloadBytes: newTotalDown,
      totalUploadBytes: newTotalUp,
    );

    // نگهداری ۳۰ ثانیه اخیر برای نمودار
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
