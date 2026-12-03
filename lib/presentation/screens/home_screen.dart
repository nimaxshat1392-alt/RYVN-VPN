import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart';
import '../widgets/connect_button.dart';
import '../widgets/traffic_indicator.dart';
import '../widgets/connection_status_card.dart';
import '../../core/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RYVN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
        actions: [
          IconButton(
            icon: const Icon(Icons.dns_outlined),
            tooltip: 'لیست سرورها',
            onPressed: () => context.push('/servers'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'تنظیمات',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.darkBackground, Color(0xFF0F172A)],
          ),
        ),
        child: Consumer<VpnProvider>(
          builder: (context, vpn, _) {
            return Column(
              children: [
                const Spacer(),
                
                if (vpn.isConnected)
                  ConnectionStatusCard(
                    serverName: vpn.activeServer?.name ?? 'سرور ناشناس',
                    ping: vpn.activeServer?.lastPingMs ?? 35, // نمایش پینگ واقعی سرور
                  ),
                
                const SizedBox(height: 40),

                if (vpn.isAutoConnecting) ...[
                  SizedBox(
                    width: 180,
                    height: 180,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 180,
                          height: 180,
                          child: CircularProgressIndicator(
                            value: vpn.autoConnectPercent / 100,
                            strokeWidth: 6,
                            color: AppTheme.primaryTeal,
                            backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.1),
                          ),
                        ),
                        Text(
                          '${vpn.autoConnectPercent}%',
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    vpn.autoConnectStage,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ] else ...[
                  ConnectButton(
                    isConnected: vpn.isConnected,
                    isBusy: vpn.isBusy,
                    onTap: () {
                      if (vpn.isConnected || vpn.isBusy) {
                        vpn.disconnect();
                      } else {
                        vpn.startAutoConnect();
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    vpn.isConnected ? 'متصل و امن' : 'برای اتصال لمس کنید',
                    style: TextStyle(
                      fontSize: 16,
                      color: vpn.isConnected ? AppTheme.primaryTeal : Colors.white54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],

                const Spacer(),

                // اتصال به آمار واقعی
                GestureDetector(
                  onTap: () => context.push('/traffic'),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 40),
                    child: TrafficIndicator(
                      uploadBytes: vpn.state.uploadBytes,
                      downloadBytes: vpn.state.downloadBytes,
                      duration: vpn.state.connectedDuration,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
