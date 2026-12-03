import 'dart:convert';

class XrayRouting {
  /// تزریق قانون "عبور ندادن ترافیک ایران" به کانفیگ Xray
  static String applyBypassIran(String originalConfigJson) {
    try {
      final Map<String, dynamic> config = jsonDecode(originalConfigJson);
      
      // ایجاد بخش routing اگر وجود ندارد
      config['routing'] ??= {
        'domainStrategy': 'IPIfNonMatch',
        'rules': []
      };
      
      final List<dynamic> rules = config['routing']['rules'] as List<dynamic>;
      
      // قانون: اگر IP مقصد مربوط به ایران بود (geoip:ir)، مستقیم ارسال شود
      rules.insert(0, {
        "type": "field",
        "ip": ["geoip:ir"],
        "outboundTag": "direct"
      });

      // قانون: اگر دامنه به .ir ختم می‌شد، مستقیم ارسال شود
      rules.insert(1, {
        "type": "field",
        "domain": ["domain:ir"],
        "outboundTag": "direct"
      });

      return jsonEncode(config);
    } catch (e) {
      // در صورت بروز خطا، کانفیگ اصلی برگردانده می‌شود
      return originalConfigJson;
    }
  }
}
