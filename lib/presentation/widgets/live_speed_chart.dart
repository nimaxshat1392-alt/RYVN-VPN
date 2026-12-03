import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../data/models/traffic_stats.dart';
import '../../core/app_theme.dart';

class LiveSpeedChart extends StatelessWidget {
  final List<TrafficStats> history;

  const LiveSpeedChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return const Center(child: Text('در حال دریافت داده‌ها...', style: TextStyle(color: Colors.white54)));
    }

    final maxY = history.map((e) => e.downloadSpeedKbps).reduce((a, b) => a > b ? a : b);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minY: 0,
          // اگر داده‌ها صفر بودند، یک عدد پایه برای مقیاس در نظر می‌گیریم
          maxY: (maxY < 10 ? 10 : maxY) * 1.2, 
          lineBarsData: [
            LineChartBarData(
              spots: history.asMap().entries.map((entry) {
                return FlSpot(
                  entry.key.toDouble(),
                  entry.value.downloadSpeedKbps,
                );
              }).toList(),
              isCurved: true,
              gradient: const LinearGradient(
                colors: [Color(0xFF00E5FF), Color(0xFF007AFF)],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00E5FF).withValues(alpha: 0.3),
                    const Color(0xFF00E5FF).withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
