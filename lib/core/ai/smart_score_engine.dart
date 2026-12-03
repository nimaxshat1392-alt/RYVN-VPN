import '../../data/models/server.dart';

class ScoredServer {
  final VpnServer server;
  final int latencyMs;
  final int loadPercent; // 0 تا 100
  final double finalScore;

  ScoredServer({
    required this.server,
    required this.latencyMs,
    required this.loadPercent,
    required this.finalScore,
  });
}

class SmartScoreEngine {
  // وزن‌دهی: تأخیر مهم‌تر است یا بار سرور؟
  static const double latencyWeight = 0.7;
  static const double loadWeight = 0.3;

  /// محاسبه امتیاز نهایی برای هر سرور (هرچه کمتر، بهتر)
  static ScoredServer calculateScore(VpnServer server, int latencyMs, int loadPercent) {
    // نرمال‌سازی (فرض می‌کنیم پینگ زیر 50 عالی و بالای 1000 بد است)
    final normalizedLatency = (latencyMs.clamp(50, 1000) - 50) / 950.0;
    
    // نرمال‌سازی بار سرور (0 تا 100)
    final normalizedLoad = loadPercent / 100.0;

    // امتیاز نهایی (ترکیب وزنی)
    final score = (normalizedLatency * latencyWeight) + (normalizedLoad * loadWeight);

    return ScoredServer(
      server: server,
      latencyMs: latencyMs,
      loadPercent: loadPercent,
      finalScore: score,
    );
  }
}
