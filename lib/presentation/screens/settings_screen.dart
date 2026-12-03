import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('اتصال خودکار در بوت'),
            value: settings.autoConnect,
            onChanged: (v) => settings.setAutoConnect(v),
          ),
          ListTile(
            title: const Text('حالت تم'),
            subtitle: Text(settings.themeMode),
            onTap: () {
              final next = settings.themeMode == 'dark' ? 'light' : 'dark';
              settings.setThemeMode(next);
            },
          ),
        ],
      ),
    );
  }
}
