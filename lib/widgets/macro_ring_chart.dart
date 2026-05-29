import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MacroRingChart extends StatelessWidget {
  const MacroRingChart({super.key, required this.consumed, required this.target});

  final double consumed;
  final double target;

  @override
  Widget build(BuildContext context) {
    final safeTarget = target <= 0 ? 1 : target;
    final clampedConsumed = consumed.clamp(0.0, safeTarget).toDouble();
    final remaining = (safeTarget - clampedConsumed).clamp(0.0, safeTarget).toDouble();
    final percent = (clampedConsumed / safeTarget).clamp(0.0, 1.0).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          height: 260,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sectionsSpace: 0,
                  centerSpaceRadius: 88,
                  sections: [
                    PieChartSectionData(value: clampedConsumed, color: const Color(0xFF2E7D32), radius: 24, showTitle: false),
                    PieChartSectionData(value: remaining, color: const Color(0xFFE5EDE5), radius: 24, showTitle: false),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${(percent * 100).round()}%', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('${consumed.round()} / ${target.round()} kcal', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Calories consumed today', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}