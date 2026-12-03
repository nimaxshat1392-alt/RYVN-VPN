import 'dart:async';
import 'package:flutter_vless/flutter_vless.dart';
import '../../core/logger.dart';
import '../../data/models/server.dart';
import '../../data/services/subscription_service.dart';

/// خط لوله خودکار: دریافت، تست موازی، انتخاب سریع‌ترین و اتصال
/// هدف: کمتر از ۱۰ ثانیه از لحظه فشردن دکمه تا برقراری اتصال
class AutoConnectUseCase {
  final SubscriptionService _subscriptionService;
  final FlutterVless _vless;

  // منابع عمومی (همه به‌روزرسانی خودکار)
  static const _sources = [
    'https://raw.githubusercontent.com/0xRadikal/Free-v2ray-Configs/main/top100.txt',
    'https://raw.githubusercontent.com/rtwo2/FastNodes/main/sub/top.txt',
    'https://raw.githubusercontent.com/rtwo2/FastNodes/main/sub/verified.txt',
  ];

  AutoConnectUseCase({
    required SubscriptionService subscriptionService,
    required FlutterVless vless,
  })  : _subscriptionService = subscriptionService,
        _vless = vless;

  /// اجرای کامل خط لوله
  /// [onProgress] برای نمایش وضعیت به کاربر (مثلاً "در حال تست ۵۰ سرور...")
  Future<VpnServer?> execute({
    void Function(String stage, int percent)? onProgress,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      // ⏱ مرحله ۱: دریافت لیست (هدف: < 2s)
      onProgress?.call('دریافت لیست سرورها...', 10);
      final servers = await _fetchAllSources();
      if (servers.isEmpty) {
        RyvnLogger.warn('AutoConnect: no servers fetched');
        return null;
      }
      RyvnLogger.info('Fetched ${servers.length} servers in ${stopwatch.elapsedMilliseconds}ms');

      // ⏱ مرحله ۲: تست موازی (هدف: < 5s)
      onProgress?.call('تست سرعت ${servers.length} سرور...', 40);
      final healthy = await _pingAllParallel(servers, onProgress);
      if (healthy.isEmpty) {
        RyvnLogger.warn('AutoConnect: no healthy server found');
        return null;
      }
      RyvnLogger.info('Found ${healthy.length} healthy servers in ${stopwatch.elapsedMilliseconds}ms');

      // ⏱ مرحله ۳: انتخاب سریع‌ترین (هدف: < 0.1s)
      onProgress?.call('انتخاب بهترین سرور...', 70);
      final fastest = _pickFastest(healthy);
      RyvnLogger.info('Fastest: ${fastest.server.name} (${fastest.delay}ms)');

      // ⏱ مرحله ۴: اتصال (هدف: < 2s)
      onProgress?.call('اتصال به ${fastest.server.name}...', 90);
      final success = await _connectTo(fastest.server);
      if (!success) {
        RyvnLogger.error('AutoConnect: connection failed');
        return null;
      }

      stopwatch.stop();
      RyvnLogger.info('✅ Connected in ${stopwatch.elapsedMilliseconds}ms');
      onProgress?.call('متصل شد!', 100);
      return fastest.server;
    } catch (e, st) {
      RyvnLogger.error('AutoConnect pipeline failed', error: e, stack: st);
      return null;
    }
  }

  /// دریافت از همه منابع به‌صورت موازی
  Future<List<VpnServer>> _fetchAllSources() async {
    final results = await Future.wait(
      _sources.map((url) => _subscriptionService.importFromUrl(url)),
    );

    // ادغام و حذف تکراری‌ها بر اساس address:port
    final seen = <String>{};
    final servers = <VpnServer>[];
    for (final list in results) {
      for (final s in list) {
        final key = '${s.address}:${s.port}';
        if (seen.add(key)) servers.add(s);
      }
    }
    return servers;
  }

  /// تست تأخیر به‌صورت موازی با محدودیت همزمانی (جلوگیری از اشباع شبکه)
  Future<List<_PingResult>> _pingAllParallel(
    List<VpnServer> servers,
    void Function(String, int)? onProgress,
  ) async {
    final results = <_PingResult>[];
    final total = servers.length;
    var completed = 0;

    // حداکثر ۲۰ تست همزمان (برای جلوگیری از اشباع)
    const concurrency = 20;
    final chunks = <List<VpnServer>>[];
    for (var i = 0; i < servers.length; i += concurrency) {
      chunks.add(servers.sublist(
        i,
        i + concurrency > servers.length ? servers.length : i + concurrency,
      ));
    }

    for (final chunk in chunks) {
      final chunkResults = await Future.wait(
        chunk.map((s) => _pingSingle(s)),
      );
      results.addAll(chunkResults.whereType<_PingResult>());
      completed += chunk.length;
      final percent = 40 + (30 * completed ~/ total); // بین ۴۰ تا ۷۰ درصد
      onProgress?.call('تست $completed از $total...', percent);
    }

    return results;
  }

  /// تست تک سرور با getServerDelay (روش رسمی flutter_vless)
  Future<_PingResult?> _pingSingle(VpnServer server) async {
    try {
      final parsed = FlutterVless.parse(server.toShareLink());
      if (parsed == null) return null;

      final config = parsed.getFullConfiguration();
      final delay = await _vless.getServerDelay(
        config: config,
        url: 'https://www.google.com/generate_204',
      );

      // تأخیر منفی یعنی خطا
      if (delay < 0) return null;
      return _PingResult(server: server, delay: delay);
    } catch (_) {
      return null;
    }
  }

  /// انتخاب سریع‌ترین از بین نتایج
  _PingResult _pickFastest(List<_PingResult> results) {
    results.sort((a, b) => a.delay.compareTo(b.delay));
    return results.first;
  }

  /// اتصال به سرور انتخاب‌شده
  Future<bool> _connectTo(VpnServer server) async {
    try {
      final parsed = FlutterVless.parse(server.toShareLink());
      if (parsed == null) return false;

      await _vless.startVless(
        remark: parsed.remark,
        config: parsed.getFullConfiguration(),
      );
      return true;
    } catch (e, st) {
      RyvnLogger.error('_connectTo failed', error: e, stack: st);
      return false;
    }
  }
}

class _PingResult {
  final VpnServer server;
  final int delay;
  const _PingResult({required this.server, required this.delay});
}
