import 'package:flutter/material.dart';
import '../../data/models/server.dart';
import '../../core/app_theme.dart';

class ServerTile extends StatelessWidget {
  final VpnServer server;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ServerTile({
    super.key,
    required this.server,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(server.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade700,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: AppTheme.cardBackground,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.1),
            child: const Icon(Icons.dns, color: AppTheme.primaryTeal),
          ),
          title: Text(
            server.name,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          subtitle: Text(
            '${server.address}:${server.port}',
            style: const TextStyle(fontSize: 12, color: Colors.white54),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${server.lastPingMs ?? "---"} ms',
              style: const TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
