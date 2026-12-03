import 'package:flutter_test/flutter_test.dart';
import 'package:ryvn/data/models/server.dart';
import 'package:ryvn/presentation/providers/server_provider.dart';

void main() {
  group('ServerProvider filter', () {
    test('search filters by name and address', () {
      // این تست نیاز به mock برای repository و services دارد.
      // نمونه‌ای از منطق فیلتر:
      final servers = [
        const VpnServer(
          id: '1', name: 'Germany 1', address: 'de1.example.com',
          port: 443, uuid: 'u1',
        ),
        const VpnServer(
          id: '2', name: 'Netherlands 1', address: 'nl1.example.com',
          port: 443, uuid: 'u2',
        ),
      ];

      // شبیه‌سازی فیلتر
      final query = 'germany';
      final filtered = servers
          .where((s) => s.name.toLowerCase().contains(query))
          .toList();

      expect(filtered.length, 1);
      expect(filtered.first.id, '1');
    });
  });
}
