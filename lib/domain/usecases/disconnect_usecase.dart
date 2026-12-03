import '../../data/services/vpn_service.dart';

class DisconnectUseCase {
  final VpnService service;
  DisconnectUseCase(this.service);

  Future<void> call() => service.disconnect();
}
