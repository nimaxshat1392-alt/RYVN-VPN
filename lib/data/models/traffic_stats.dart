/// مدل داده‌ای برای نگهداری آمار ترافیک در هر لحظه
class TrafficStats {
  final DateTime timestamp;
  final double downloadSpeedKbps;
  final double uploadSpeedKbps;
  final int totalDownloadBytes;
  final int totalUploadBytes;

  const TrafficStats({
    required this.timestamp,
    required this.downloadSpeedKbps,
    required this.uploadSpeedKbps,
    required this.totalDownloadBytes,
    required this.totalUploadBytes,
  });

  factory TrafficStats.empty() {
    return TrafficStats(
      timestamp: DateTime.now(),
      downloadSpeedKbps: 0,
      uploadSpeedKbps: 0,
      totalDownloadBytes: 0,
      totalUploadBytes: 0,
    );
  }
}
