import 'package:flutter/material.dart';
import '../../data/models/server.dart';

class ServerTile extends StatelessWidget {
  final VpnServer server;
  final VoidCallback onTap;

  const ServerTile({super.key, required this.server, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.dns),
      title: Text(server.name),
      subtitle: Text('${server.address}:${server.port}'),
      trailing: server.lastPingMs != null
          ? Text('${server.lastPingMs}ms')
          : const SizedBox.shrink(),
      onTap: onTap,
    );
  }
}
