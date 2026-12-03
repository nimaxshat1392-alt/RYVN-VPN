import 'package:flutter_vless/flutter_vless.dart';
import '../../data/models/server.dart';
import '../logger.dart';
import 'smart_score_engine.dart';

class SmartConnector {
  final FlutterVless _vless;

  SmartConnector(this._vless);

  /// تلاش برای اتصال به بهترین سرور از بین لیست پیشنهادی
  Future<VpnServer?> connectBest(List<VpnServer> candidateServers) async {
    if (candidateServers.isEmpty) return null;

    // ۱. تست پینگ همه سرورها
    final List<ScoredServer> scoredServers = [];
    
    for (final server in candidateServers) {
      try {
        final parsed = FlutterVless.parse(server.toShareLink());
        if (parsed == null) continue;

        // دریافت تأخیر (Ping)
        final latency = await _vless.getServerDelay(
          config: parsed.getFullConfiguration(),
          url: 'https://www.google.com/generate_204',
        );

        if (latency > 0) {
          // شبیه‌سازی دریافت بار سرور (در نسخه واقعی از API سرور خوانده می‌شود)
          final simulatedLoad = (server.address.hashCode % 80) + 10; 
          
          scoredServers.add(
            SmartScoreEngine.calculateScore(server, latency, simulatedLoad)
          );
        }
      } catch (e) {
        RyvnLogger.error('Ping failed for ${server.name}');
      }
    }

    if (scoredServers.isEmpty) return null;

    // ۲. مرتب‌سازی بر اساس امتیاز (کمترین امتیاز = بهترین)
    scoredServers.sort((a, b) => a.finalScore.compareTo(b.finalScore));

    // ۳. تلاش برای اتصال به ۳ سرور برتر
    for (var i = 0; i < scoredServers.length && i < 3; i++) {
      final bestCandidate = scoredServers[i];
      try {
        RyvnLogger.info('AI trying to connect to: ${bestCandidate.server.name}');
        
        final parsed = FlutterVless.parse(bestCandidate.server.toShareLink());
        if (parsed == null) continue;

        await _vless.startVless(
          remark: parsed.remark,
          config: parsed.getFullConfiguration(),
        );
        
        return bestCandidate.server; // اتصال موفق!
      } catch (e) {
        RyvnLogger.warn('Failed to connect to ${bestCandidate.server.name}, trying next...');
      }
    }

    return null; // همه تلاش‌ها ناموفق
  }
}
