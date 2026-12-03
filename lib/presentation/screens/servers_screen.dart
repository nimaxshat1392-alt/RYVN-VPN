import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/server_provider.dart';
import '../providers/vpn_provider.dart';
import '../widgets/server_tile.dart';

class ServersScreen extends StatelessWidget {
  const ServersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سرورها')),
      body: Consumer<ServerProvider>(
        builder: (context, servers, _) {
          if (servers.servers.isEmpty) {
            return const Center(child: Text('سروری موجود نیست'));
          }
          return ListView.builder(
            itemCount: servers.servers.length,
            itemBuilder: (context, index) {
              final s = servers.servers[index];
              return ServerTile(
                server: s,
                onTap: () => context.read<VpnProvider>().connect(s),
              );
            },
          );
        },
      ),
    );
  }
}
