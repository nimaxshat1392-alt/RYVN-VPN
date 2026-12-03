import 'package:flutter/foundation.dart';

/// مدل سرور VPN که تمام فیلدهای لازم برای VLESS + Reality را نگه می‌دارد
@immutable
class VpnServer {
  final String id;
  final String name;
  final String address;
  final int port;
  final String uuid;
  final String protocol;
  final String security;
  final String? flow;
  final String? sni;
  final String? fingerprint;
  final String? publicKey;
  final String? shortId;
  final String? spiderX;
  final String? network;
  final String? path;
  final String? host;
  final bool isFavorite;
  final int? lastPingMs;
  final DateTime? lastConnectedAt;

  const VpnServer({
    required this.id,
    required this.name,
    required this.address,
    required this.port,
    required this.uuid,
    this.protocol = 'vless',
    this.security = 'reality',
    this.flow = 'xtls-rprx-vision',
    this.sni,
    this.fingerprint,
    this.publicKey,
    this.shortId,
    this.spiderX,
    this.network,
    this.path,
    this.host,
    this.isFavorite = false,
    this.lastPingMs,
    this.lastConnectedAt,
  });

  String toShareLink() {
    final params = <String, String>{
      'type': network ?? 'tcp',
      'security': security,
      'flow': flow ?? 'xtls-rprx-vision',
      if (sni != null) 'sni': sni!,
      if (fingerprint != null) 'fp': fingerprint!,
      if (publicKey != null) 'pbk': publicKey!,
      if (shortId != null) 'sid': shortId!,
      if (spiderX != null) 'spx': spiderX!,
      if (path != null) 'path': path!,
      if (host != null) 'host': host!,
    };
    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    return 'vless://$uuid@$address:$port?$query#$name';
  }

  factory VpnServer.fromJson(Map<String, dynamic> json) {
    return VpnServer(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String,
      port: json['port'] as int,
      uuid: json['uuid'] as String,
      protocol: json['protocol'] as String? ?? 'vless',
      security: json['security'] as String? ?? 'reality',
      flow: json['flow'] as String?,
      sni: json['sni'] as String?,
      fingerprint: json['fingerprint'] as String?,
      publicKey: json['publicKey'] as String?,
      shortId: json['shortId'] as String?,
      spiderX: json['spiderX'] as String?,
      network: json['network'] as String?,
      path: json['path'] as String?,
      host: json['host'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      lastPingMs: json['lastPingMs'] as int?,
      lastConnectedAt: json['lastConnectedAt'] != null
          ? DateTime.parse(json['lastConnectedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'port': port,
        'uuid': uuid,
        'protocol': protocol,
        'security': security,
        'flow': flow,
        'sni': sni,
        'fingerprint': fingerprint,
        'publicKey': publicKey,
        'shortId': shortId,
        'spiderX': spiderX,
        'network': network,
        'path': path,
        'host': host,
        'isFavorite': isFavorite,
        'lastPingMs': lastPingMs,
        'lastConnectedAt': lastConnectedAt?.toIso8601String(),
      };

  VpnServer copyWith({
    String? name,
    bool? isFavorite,
    int? lastPingMs,
    DateTime? lastConnectedAt,
  }) {
    return VpnServer(
      id: id,
      name: name ?? this.name,
      address: address,
      port: port,
      uuid: uuid,
      protocol: protocol,
      security: security,
      flow: flow,
      sni: sni,
      fingerprint: fingerprint,
      publicKey: publicKey,
      shortId: shortId,
      spiderX: spiderX,
      network: network,
      path: path,
      host: host,
      isFavorite: isFavorite ?? this.isFavorite,
      lastPingMs: lastPingMs ?? this.lastPingMs,
      lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
    );
  }
}
