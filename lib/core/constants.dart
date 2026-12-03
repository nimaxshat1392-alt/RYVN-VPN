/// ثابت‌های سراسری اپلیکیشن RYVN
class AppConstants {
  static const String appName = 'RYVN';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.ryvn.vpn';

  /// نام گروه اشتراک‌گذاری برای iOS App Group
  static const String iosAppGroup = 'group.com.ryvn.vpn';

  /// شناسه تونل برای Network Extension در iOS
  static const String iosTunnelBundleId = 'com.ryvn.vpn.tunnel';

  /// کلیدهای ذخیره‌سازی محلی
  static const String keyServers = 'ryvn_servers';
  static const String keyActiveServer = 'ryvn_active_server';
  static const String keyVpnEnabled = 'ryvn_vpn_enabled';
  static const String keyThemeMode = 'ryvn_theme_mode';
  static const String keyAutoConnect = 'ryvn_auto_connect';

  /// پیش‌فرض‌های اتصال
  static const int defaultMtu = 1500;
  static const int defaultPingIntervalSeconds = 30;
  static const int maxReconnectAttempts = 5;
  static const int reconnectBackoffMs = 2000;

  /// پروتکل پیش‌فرض (VLESS + Reality)
  static const String defaultProtocol = 'vless';
  static const String defaultSecurity = 'reality';
  static const String defaultFlow = 'xtls-rprx-vision';
}
