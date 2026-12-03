enum VpnConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

class VpnConnectionState {
  final VpnConnectionStatus status;
  final String? serverId;
  final String? errorMessage;
  final Duration connectedDuration;
  final int downloadBytes;
  final int uploadBytes;

  const VpnConnectionState({
    this.status = VpnConnectionStatus.disconnected,
    this.serverId,
    this.errorMessage,
    this.connectedDuration = Duration.zero,
    this.downloadBytes = 0,
    this.uploadBytes = 0,
  });

  VpnConnectionState copyWith({
    VpnConnectionStatus? status,
    String? serverId,
    String? errorMessage,
    Duration? connectedDuration,
    int? downloadBytes,
    int? uploadBytes,
  }) {
    return VpnConnectionState(
      status: status ?? this.status,
      serverId: serverId ?? this.serverId,
      errorMessage: errorMessage ?? this.errorMessage,
      connectedDuration: connectedDuration ?? this.connectedDuration,
      downloadBytes: downloadBytes ?? this.downloadBytes,
      uploadBytes: uploadBytes ?? this.uploadBytes,
    );
  }
}
