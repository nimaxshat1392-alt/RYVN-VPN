import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/traffic_provider.dart';
import '../widgets/live_speed_chart.dart';
import '../widgets/traffic_indicator.dart';
import '../../core/app_theme.dart';

class TrafficDetailsScreen extends StatefulWidget {
  const TrafficDetailsScreen({super.key});

  @override
  State<TrafficDetailsScreen> createState() => _TrafficDetailsScreenState();
}

class _TrafficDetailsScreenState extends State<TrafficDetailsScreen> {
  @override
  void initState() {
    super.initState();
    // شروع دریافت آمار هنگام باز شدن صفحه
    context.read<TrafficProvider>().startTracking();
  }

  @override
  void dispose() {
    // توقف دریافت آمار هنگام بستن صفحه برای جلوگیری از مصرف باتری
    context.read<TrafficProvider>().stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(title: const Text('آمار زنده ترافیک')),
      body: Consumer<TrafficProvider>(
        builder: (context, traffic, _) {
          return Column(
            children: [
              const SizedBox(height: 24),
              
              // نمایش سرعت لحظه‌ای
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _speedBadge(Icons.arrow_downward, '${traffic.current.downloadSpeedKbps.toStringAsFixed(1)} KB/s', Colors.greenAccent),
                  _speedBadge(Icons.arrow_upward, '${traffic.current.uploadSpeedKbps.toStringAsFixed(1)} KB/s', Colors.orangeAccent),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // نمودار زنده
              Expanded(
                child: LiveSpeedChart(history: traffic.history),
              ),

              // نمایش کل مصرف
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: TrafficIndicator(
                  uploadBytes: traffic.current.totalUploadBytes,
                  downloadBytes: traffic.current.totalDownloadBytes,
                  duration: const Duration(minutes: 5), // باید به تایمر اتصال وصل شود
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _speedBadge(IconData icon, String speed, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            speed,
            style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
