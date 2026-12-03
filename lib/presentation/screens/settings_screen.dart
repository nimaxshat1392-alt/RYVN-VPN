import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../../core/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('عمومی'),
          _buildSettingCard(
            children: [
              SwitchListTile(
                title: const Text('اتصال خودکار', style: TextStyle(color: Colors.white)),
                subtitle: const Text('اتصال به سریع‌ترین سرور در هنگام باز شدن', style: TextStyle(color: Colors.white54, fontSize: 12)),
                value: settings.autoConnect,
                activeColor: AppTheme.primaryTeal,
                onChanged: (v) => settings.toggleAutoConnect(v),
              ),
              const Divider(color: Colors.white12),
              SwitchListTile(
                title: const Text('حالت تاریک', style: TextStyle(color: Colors.white)),
                subtitle: const Text('تغییر تم اپلیکیشن', style: TextStyle(color: Colors.white54, fontSize: 12)),
                value: settings.themeMode == ThemeMode.dark,
                activeColor: AppTheme.primaryTeal,
                onChanged: (v) => settings.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('پروتکل و اتصال'),
          _buildSettingCard(
            children: [
              const ListTile(
                title: Text('پروتکل پیش‌فرض', style: TextStyle(color: Colors.white)),
                subtitle: Text('VLESS + Reality', style: TextStyle(color: AppTheme.primaryTeal)),
                trailing: Icon(Icons.chevron_right, color: Colors.white54),
              ),
              const Divider(color: Colors.white12),
              const ListTile(
                title: Text('پورت پیش‌فرض', style: TextStyle(color: Colors.white)),
                subtitle: Text('443', style: TextStyle(color: Colors.white54)),
                trailing: Icon(Icons.chevron_right, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('درباره'),
          _buildSettingCard(
            children: [
              const ListTile(
                leading: Icon(Icons.info_outline, color: AppTheme.primaryTeal),
                title: Text('نسخه RYVN', style: TextStyle(color: Colors.white)),
                subtitle: Text('v1.0.0', style: TextStyle(color: Colors.white54)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(color: AppTheme.primaryTeal, fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSettingCard({required List<Widget> children}) {
    return Card(
      color: AppTheme.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(children: children),
    );
  }
}
