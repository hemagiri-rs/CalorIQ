import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_log.dart';
import '../providers/meal_provider.dart';
import '../widgets/meal_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  String _shortWeekday(DateTime date) {
    const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[date.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MealProvider>(
      builder: (context, mealProvider, _) {
        final days = mealProvider.lastSevenDays();
        final calories = mealProvider.weeklyCalories();
        final averages = mealProvider.weeklyMacroAverages();
        final selectedLogs = mealProvider.logsForSelectedDate();
        final selectedDate = mealProvider.selectedDate;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Progress', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Review calories, macro averages, and daily meal logs over the last week.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Calories - Last 7 days', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 240,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              barTouchData: BarTouchData(enabled: true),
                              titlesData: FlTitlesData(
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 42,
                                    getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(fontSize: 10)),
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();
                                      if (index < 0 || index >= days.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(_shortWeekday(days[index]), style: const TextStyle(fontSize: 10)),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              gridData: const FlGridData(show: true),
                              borderData: FlBorderData(show: false),
                              barGroups: List.generate(
                                days.length,
                                (index) => BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: calories[index],
                                      width: 16,
                                      borderRadius: BorderRadius.circular(12),
                                      color: const Color(0xFF2E7D32),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly macro averages', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 220,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 44,
                              sections: [
                                PieChartSectionData(
                                  value: averages['Protein'] ?? 0,
                                  color: const Color(0xFF2E7D32),
                                  title: 'P',
                                  radius: 70,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                                PieChartSectionData(
                                  value: averages['Carbs'] ?? 0,
                                  color: const Color(0xFF81C784),
                                  title: 'C',
                                  radius: 70,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                                PieChartSectionData(
                                  value: averages['Fat'] ?? 0,
                                  color: const Color(0xFFFFB300),
                                  title: 'F',
                                  radius: 70,
                                  titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _LegendChip(label: 'Protein ${averages['Protein']!.round()}g', color: const Color(0xFF2E7D32)),
                            _LegendChip(label: 'Carbs ${averages['Carbs']!.round()}g', color: const Color(0xFF81C784)),
                            _LegendChip(label: 'Fat ${averages['Fat']!.round()}g', color: const Color(0xFFFFB300)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Select day', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(days.length, (index) {
                      final date = days[index];
                      final isSelected = dayKeyFromDate(date) == dayKeyFromDate(selectedDate);
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text('${_shortWeekday(date)} ${date.day}'),
                          selected: isSelected,
                          onSelected: (_) => mealProvider.setSelectedDate(date),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Meals for ${selectedDate.month}/${selectedDate.day}/${selectedDate.year}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                if (selectedLogs.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('No meals logged for this day yet.'),
                    ),
                  )
                else
                  ...selectedLogs.map(
                    (meal) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Dismissible(
                        key: ValueKey(meal.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade400,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => mealProvider.deleteMeal(meal.id),
                        child: MealCard(
                          title: meal.mealName,
                          subtitle: meal.source == 'plan' ? 'Planned meal' : 'Logged meal',
                          calories: meal.calories,
                          protein: meal.protein,
                          carbs: meal.carbs,
                          fat: meal.fat,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => mealProvider.deleteMeal(meal.id),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(backgroundColor: color, radius: 7),
      label: Text(label),
      side: BorderSide(color: color.withValues(alpha: 0.2)),
      backgroundColor: color.withValues(alpha: 0.09),
    );
  }
}