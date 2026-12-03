import 'package:flutter_vless/flutter_vless.dart';

/// پیکربندی سراسری موتور flutter_vless برای RYVN
/// شامل اتصال مجدد خودکار و نوتیفیکیشن اندروید
class RyvnVlessOptions {
  static VlessOptions build() {
    return const VlessOptions(
      // ⭐️ اتصال مجدد خودکار: قلب مقاومت VPN در برابر فیلترینگ
      reconnect: ReconnectOptions(
        enabled: true, // فعال‌سازی
        initialDelay: Duration(seconds: 1), // اولین تلاش پس از ۱ ثانیه
        maxDelay: Duration(seconds: 30), // حداکثر تأخیر بین تلاش‌ها
        maxAttempts: 0, // ۰ = بی‌نهایت تلاش (تا وقتی کاربر قطع نکند)
      ),

      // 🔔 نوتیفیکیشن اندروید (جلوگیری از kill شدن سرویس توسط سیستم)
      notification: NotificationOptions(
        iconResourceType: 'mipmap',
        iconResourceName: 'ic_launcher',
        buttonLabel: 'قطع اتصال',
        action: VlessNotificationAction.disconnect,
      ),

      // 🛡️ گزینه‌های حفاظتی (در صورت پشتیبانی بک‌اند)
      protection: ProtectionOptions(
        // بسته به نیاز، می‌توانید محافظت‌های اضافی فعال کنید
      ),

      // 📊 عیب‌یابی (بدون لاگ کردن اطلاعات حساس)
      diagnostics: DiagnosticsOptions(
        // در صورت نیاز به دیباگ، می‌توانید محدودیت‌ها را تنظیم کنید
      ),
    );
  }
}
