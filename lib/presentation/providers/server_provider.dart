import 'package:flutter/foundation.dart';
import '../../data/models/server.dart';
import '../../data/repositories/server_repository.dart';

class ServerProvider extends ChangeNotifier {
  final ServerRepository repository;
  List<VpnServer> _servers = [];

  ServerProvider(this.repository);

  List<VpnServer> get servers => List.unmodifiable(_servers);

  Future<void> load() async {
    _servers = await repository.loadServers();
    notifyListeners();
  }

  Future<void> add(VpnServer server) async {
    await repository.addServer(server);
    await load();
  }

  Future<void> remove(String id) async {
    await repository.removeServer(id);
    await load();
  }
}
