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
        _glassCard(Icons.arrow_upward, 'آپلود', _formatBytes(uploadBytes), Colors.orangeAccent),
        _glassCard(Icons.arrow_downward, 'دانلود', _formatBytes(downloadBytes), Colors.greenAccent),
        _glassCard(Icons.timer, 'مدت', _formatDuration(duration), Colors.purpleAccent),
      ],
    );
  }

  Widget _glassCard(IconData icon, String label, String value, Color color) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
        ],
      ),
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
