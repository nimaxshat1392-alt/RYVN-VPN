import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/logger.dart';
import '../models/server.dart';

/// ذخیره‌سازی امن UUID و اطلاعات حساس سرورها
/// در اندروید از EncryptedSharedPreferences (AES-GCM) و در iOS از Keychain استفاده می‌کند.
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _uuidKeyPrefix = 'ryvn_uuid_';
  static const _fullServerKeyPrefix = 'ryvn_server_';

  /// ذخیره امن UUID برای یک سرور مشخص
  Future<void> saveUuid(String serverId, String uuid) async {
    try {
      await _storage.write(key: '$_uuidKeyPrefix$serverId', value: uuid);
      RyvnLogger.info('UUID saved securely for server $serverId');
    } catch (e, st) {
      RyvnLogger.error('saveUuid failed', error: e, stack: st);
    }
  }

  /// بازیابی UUID امن
  Future<String?> readUuid(String serverId) async {
    try {
      return await _storage.read(key: '$_uuidKeyPrefix$serverId');
    } catch (e, st) {
      RyvnLogger.error('readUuid failed', error: e, stack: st);
      return null;
    }
  }

  /// ذخیره کل اطلاعات سرور (شامل UUID، کلید عمومی Reality و shortId)
  /// این متد برای وقتی است که بخواهید کل کانفیگ را امن نگه دارید.
  Future<void> saveServerSecurely(VpnServer server) async {
    try {
      final json = jsonEncode(server.toJson());
      await _storage.write(key: '$_fullServerKeyPrefix${server.id}', value: json);
    } catch (e, st) {
      RyvnLogger.error('saveServerSecurely failed', error: e, stack: st);
    }
  }

  Future<VpnServer?> readServerSecurely(String serverId) async {
    try {
      final raw = await _storage.read(key: '$_fullServerKeyPrefix$serverId');
      if (raw == null) return null;
      return VpnServer.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e, st) {
      RyvnLogger.error('readServerSecurely failed', error: e, stack: st);
      return null;
    }
  }

  /// حذف امن اطلاعات یک سرور
  Future<void> deleteServer(String serverId) async {
    await _storage.delete(key: '$_uuidKeyPrefix$serverId');
    await _storage.delete(key: '$_fullServerKeyPrefix$serverId');
  }

  /// پاک‌سازی کامل (برای خروج از حساب یا ریست)
  Future<void> wipeAll() async {
    await _storage.deleteAll();
  }
}
