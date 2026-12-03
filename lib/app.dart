import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'presentation/providers/vpn_provider.dart';
import 'data/services/vpn_service.dart';
import 'routing/app_router.dart';

class RyvnApp extends StatelessWidget {
  const RyvnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => VpnProvider(VpnService()..initialize()),
        ),
      ],
      child: MaterialApp.router(
        title: 'RYVN',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        darkTheme: ThemeData.dark(useMaterial3: true),
        routerConfig: appRouter,
      ),
    );
  }
}
