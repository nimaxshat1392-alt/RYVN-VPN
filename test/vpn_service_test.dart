import 'package:flutter_test/flutter_test.dart';
import 'package:ryvn/data/models/server.dart';
import 'package:ryvn/data/models/connection_state.dart';

void main() {
  group('VpnServer', () {
    test('toShareLink creates a valid vless link', () {
      const server = VpnServer(
        id: 'test-1',
        name: 'Test Server',
        address: 'example.com',
        port: 443,
        uuid: '123e4567-e89b-12d3-a456-426614174000',
        security: 'reality',
        sni: 'www.microsoft.com',
        publicKey: 'pubkey123',
        shortId: 'shortid',
        fingerprint: 'chrome',
      );

      final link = server.toShareLink();

      expect(link, startsWith('vless://'));
      expect(link, contains('@example.com:443'));
      expect(link, contains('security=reality'));
      expect(link, contains('sni=www.microsoft.com'));
    });

    test('fromJson round-trip preserves data', () {
      const server = VpnServer(
        id: 'srv-1',
        name: 'Round Trip',
        address: '1.2.3.4',
        port: 8443,
        uuid: 'uuid-test',
      );

      final restored = VpnServer.fromJson(server.toJson());

      expect(restored.id, server.id);
      expect(restored.address, server.address);
      expect(restored.port, server.port);
    });
  });

  group('VpnConnectionState', () {
    test('copyWith updates only specified fields', () {
      const initial = VpnConnectionState();
      final updated = initial.copyWith(
        status: VpnConnectionStatus.connected,
        downloadBytes: 1024,
      );

      expect(updated.status, VpnConnectionStatus.connected);
      expect(updated.downloadBytes, 1024);
      expect(updated.uploadBytes, 0); // دست‌نخورده
    });
  });
}
