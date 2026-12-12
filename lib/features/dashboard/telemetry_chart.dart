import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/scooter_models.dart';

class TelemetryChart extends StatelessWidget {
  const TelemetryChart({super.key, required this.accent, required this.history});
  final Color accent;
  final List<Telemetry> history;

  @override
  Widget build(BuildContext context) {
    final spots = history.isEmpty
        ? const [
            FlSpot(0, 7),
            FlSpot(1, 12),
            FlSpot(2, 11),
            FlSpot(3, 18),
            FlSpot(4, 16),
            FlSpot(5, 21),
            FlSpot(6, 19),
            FlSpot(7, 23),
            FlSpot(8, 20),
            FlSpot(9, 24),
          ]
        : [
            for (var index = 0; index < history.length; index++)
              FlSpot(index.toDouble(), history[index].speedKmh),
          ];
    final highestSpeed = spots.fold<double>(0, (max, spot) => spot.y > max ? spot.y : max);
    final maxY = (highestSpeed + 4).clamp(12, 40).toDouble();
    return SizedBox(
      height: 130,
      child: LineChart(LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [LineChartBarData(
          isCurved: true,
          color: accent,
          barWidth: 3,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(show: true, color: accent.withOpacity(.12)),
          spots: spots,
        )],
      )),
    );
  }
}
