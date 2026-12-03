import '../../data/models/server.dart';
import '../../data/services/vpn_service.dart';

class ConnectUseCase {
  final VpnService service;
  ConnectUseCase(this.service);

  Future<bool> call(VpnServer server) => service.connect(server);
}
