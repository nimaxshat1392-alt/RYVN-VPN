import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart';
import '../widgets/connect_button.dart';
import '../widgets/traffic_indicator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RYVN'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: Consumer<VpnProvider>(
        builder: (context, vpn, _) {
          return Column(
            children: [
              const Spacer(),
              ConnectButton(
                isConnected: vpn.isConnected,
                isBusy: vpn.isBusy,
                onTap: () => vpn.toggle(vpn.activeServer),
              ),
              const SizedBox(height: 24),
              Text(
                vpn.state.status.name.toUpperCase(),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (vpn.activeServer != null)
                Text('سرور: ${vpn.activeServer!.name}'),
              const Spacer(),
              TrafficIndicator(
                uploadBytes: vpn.state.uploadBytes,
                downloadBytes: vpn.state.downloadBytes,
                duration: vpn.state.connectedDuration,
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}
