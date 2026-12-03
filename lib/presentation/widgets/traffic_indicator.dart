import 'package:flutter/material.dart';

class TrafficIndicator extends StatelessWidget {
  final int uploadBytes;
  final int downloadBytes;
  final Duration duration;

  const TrafficIndicator({
    super.key,
    required this.uploadBytes,
    required this.downloadBytes,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _metric(Icons.arrow_upward, 'آپلود', _formatBytes(uploadBytes)),
        _metric(Icons.arrow_downward, 'دانلود', _formatBytes(downloadBytes)),
        _metric(Icons.timer, 'مدت', _formatDuration(duration)),
      ],
    );
  }

  Widget _metric(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
