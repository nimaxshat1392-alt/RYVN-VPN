import '../../data/models/server.dart';
import '../../data/repositories/server_repository.dart';

class LoadServersUseCase {
  final ServerRepository repository;
  LoadServersUseCase(this.repository);

  Future<List<VpnServer>> call() => repository.loadServers();
}
