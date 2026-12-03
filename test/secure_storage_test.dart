import 'package:flutter_test/flutter_test.dart';
import 'package:ryvn/data/services/secure_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SecureStorageService', () {
    late SecureStorageService storage;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      storage = SecureStorageService();
    });

    test('saveUuid and readUuid work correctly', () async {
      await storage.saveUuid('srv-1', 'uuid-secret-123');
      final result = await storage.readUuid('srv-1');
      expect(result, 'uuid-secret-123');
    });

    test('readUuid returns null for unknown key', () async {
      final result = await storage.readUuid('unknown');
      expect(result, isNull);
    });
  });
}
