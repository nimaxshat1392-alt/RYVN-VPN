import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_vless/flutter_vless.dart';
import '../../core/logger.dart';
import '../models/server.dart';

/// دریافت و پارس لینک اشتراک با استفاده از پارسر رسمی flutter_vless
/// (پشتیبانی خودکار از base64، Clash YAML، sing-box JSON و لیست لینک‌ها)
class SubscriptionService {
  /// دریافت محتوای خام اشتراک از URL
  Future<String?> fetchRaw(String url) async {
    try {
      final res = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 20),
          );
      if (res.statusCode != 200) {
        RyvnLogger.warn('Subscription HTTP ${res.statusCode}');
        return null;
      }
      return res.body;
    } catch (e, st) {
      RyvnLogger.error('fetchRaw failed', error: e, stack: st);
      return null;
    }
  }

  /// پارس کامل اشتراک با parseMany (لیست کامل پروفایل‌ها)
  Future<List<VpnServer>> importFromUrl(String url) async {
    final raw = await fetchRaw(url);
    if (raw == null) return [];

    try {
      final profiles = FlutterVless.parseMany(raw);
      final servers = <VpnServer>[];

      for (var i = 0; i < profiles.length; i++) {
        final p = profiles[i];
        // نام نمایشی: اگر ریمارک خالی بود، از دامنه + شماره استفاده می‌کنیم
        final name = p.remark.isNotEmpty
            ? p.remark
            : 'سرور ${i + 1} - ${p.host ?? "ناشناس"}';

        servers.add(
          VpnServer(
            id: '${p.host}_${p.port}_$i', // شناسه یکتا
            name: name,
            address: p.host ?? '',
            port: p.port ?? 443,
            uuid: p.id ?? '',
            protocol: p.protocol,
            security: p.security,
            flow: p.flow,
            sni: p.sni,
            fingerprint: p.fingerprint,
            publicKey: p.publicKey,
            shortId: p.shortId,
            spiderX: p.spiderX,
            network: p.network,
            path: p.path,
            host: p.host,
          ),
        );
      }

      RyvnLogger.info('Subscription imported: ${servers.length} servers');
      return servers;
    } catch (e, st) {
      RyvnLogger.error('parseMany failed', error: e, stack: st);
      return [];
    }
  }

  /// افزودن یک لینک تک (vless://, vmess://, ...) از کلیپ‌بورد
  VpnServer? importFromShareLink(String link) {
    try {
      final p = FlutterVless.parse(link);
      return VpnServer(
        id: '${p.host}_${p.port}_${DateTime.now().millisecondsSinceEpoch}',
        name: p.remark.isNotEmpty ? p.remark : 'سرور جدید',
        address: p.host ?? '',
        port: p.port ?? 443,
        uuid: p.id ?? '',
        protocol: p.protocol,
        security: p.security,
        flow: p.flow,
        sni: p.sni,
        fingerprint: p.fingerprint,
        publicKey: p.publicKey,
        shortId: p.shortId,
        spiderX: p.spiderX,
        network: p.network,
        path: p.path,
        host: p.host,
      );
    } catch (e, st) {
      RyvnLogger.error('importFromShareLink failed', error: e, stack: st);
      return null;
    }
  }
}
