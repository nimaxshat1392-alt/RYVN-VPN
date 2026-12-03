import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/server.dart';

/// دریافت و پارس لینک‌های اشتراک
class SubscriptionService {
  Future<List<VpnServer>> fetch(String url) async {
    final res = await http.get(Uri.parse(url));
    if (res.statusCode != 200) return [];
    final body = utf8.decode(base64.decode(res.body.trim()));
    final servers = <VpnServer>[];
    for (final line in body.split('\n')) {
      if (line.startsWith('vless://')) {
        final s = _parseVless(line);
        if (s != null) servers.add(s);
      }
    }
    return servers;
  }

  VpnServer? _parseVless(String link) {
    try {
      final uri = Uri.parse(link);
      final params = uri.queryParameters;
      return VpnServer(
        id: uri.fragment.isNotEmpty ? uri.fragment : uri.host,
        name: uri.fragment,
        address: uri.host,
        port: uri.port,
        uuid: uri.userInfo,
        security: params['security'] ?? 'reality',
        sni: params['sni'],
        fingerprint: params['fp'],
        publicKey: params['pbk'],
        shortId: params['sid'],
        network: params['type'],
        path: params['path'],
        host: params['host'],
      );
    } catch (_) {
      return null;
    }
  }
}
