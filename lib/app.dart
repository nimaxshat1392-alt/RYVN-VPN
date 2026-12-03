import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/providers/vpn_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/server_provider.dart';
import 'presentation/providers/traffic_provider.dart';
import 'data/services/vpn_service.dart';
import 'data/repositories/settings_repository.dart';
import 'routing/app_router.dart';
import 'core/app_theme.dart';

class RyvnApp extends StatelessWidget {
  const RyvnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => VpnProvider(VpnService()..initialize()),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(SettingsRepository())..loadSettings(),
        ),
        ChangeNotifierProvider(
          create: (_) => ServerProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => TrafficProvider(), // اضافه شدن پرووایدر ترافیک
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp.router(
            title: 'RYVN',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            routerConfig: appRouter,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
