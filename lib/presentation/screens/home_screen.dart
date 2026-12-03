import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart';
import '../widgets/server_tile.dart';
import '../../data/models/server.dart';
import '../../core/app_theme.dart';

class ServersScreen extends StatefulWidget {
  const ServersScreen({super.key});

  @override
  State<ServersScreen> createState() => _ServersScreenState();
}

class _ServersScreenState extends State<ServersScreen> {
  String _query = '';

  // نمونه داده برای نمایش (در نسخه نهایی از دیتابیس خوانده می‌شود)
  final List<VpnServer> _dummyServers = [
    const VpnServer(id: '1', name: 'Germany - Frankfurt', address: 'de1.ryvn.net', port: 443, uuid: 'uuid-1', lastPingMs: 42),
    const VpnServer(id: '2', name: 'Netherlands - Amsterdam', address: 'nl1.ryvn.net', port: 443, uuid: 'uuid-2', lastPingMs: 58),
    const VpnServer(id: '3', name: 'France - Paris', address: 'fr1.ryvn.net', port: 443, uuid: 'uuid-3', lastPingMs: 75),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _dummyServers.where((s) =>
        s.name.toLowerCase().contains(_query.toLowerCase()) ||
        s.address.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text('سرورهای RYVN'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'جستجوی سرور...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
      ),
      body: filtered.isEmpty
          ? const Center(child: Text('سروری یافت نشد', style: TextStyle(color: Colors.white54)))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final s = filtered[index];
                return ServerTile(
                  server: s,
                  onTap: () {
                    context.read<VpnProvider>().connect(s);
                    Navigator.pop(context);
                  },
                  onDelete: () {
                    setState(() => _dummyServers.removeWhere((x) => x.id == s.id));
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryTeal,
        foregroundColor: Colors.black,
        onPressed: () {
          // TODO: باز کردن دیالوگ افزودن سرور جدید
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
