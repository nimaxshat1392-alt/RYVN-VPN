enum VpnConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  reconnecting,
  error,
}

class VpnConnectionState {
  final VpnConnectionStatus status;
  final String? serverId;
  final String? errorMessage;
  final Duration connectedDuration;
  final int uploadBytes;
  final int downloadBytes;

  const VpnConnectionState({
    this.status = VpnConnectionStatus.disconnected,
    this.serverId,
    this.errorMessage,
    this.connectedDuration = Duration.zero,
    this.uploadBytes = 0,
    this.downloadBytes = 0,
  });

  VpnConnectionState copyWith({
    VpnConnectionStatus? status,
    String? serverId,
    String? errorMessage,
    Duration? connectedDuration,
    int? uploadBytes,
    int? downloadBytes,
  }) {
    return VpnConnectionState(
      status: status ?? this.status,
      serverId: serverId ?? this.serverId,
      errorMessage: errorMessage ?? this.errorMessage,
      connectedDuration: connectedDuration ?? this.connectedDuration,
      uploadBytes: uploadBytes ?? this.uploadBytes,
      downloadBytes: downloadBytes ?? this.downloadBytes,
    );
  }
}
