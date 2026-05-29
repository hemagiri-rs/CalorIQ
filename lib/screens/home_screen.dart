import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/meal_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/macro_bar.dart';
import '../widgets/macro_ring_chart.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onGenerateMealPlan});

  final VoidCallback onGenerateMealPlan;

  String _todayLabel() {
    const weekdays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, MealProvider>(
      builder: (context, userProvider, mealProvider, _) {
        final profile = userProvider.profile!;
        final caloriesTarget = profile.dailyCaloriesTarget;
        final caloriesConsumed = mealProvider.caloriesForToday();
        final remainingCalories = (caloriesTarget - caloriesConsumed).clamp(0, caloriesTarget);
        final macros = profile.macroTargets;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF4CAF50)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_todayLabel(), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Text(
                              'Hello, ${profile.name}',
                              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            Text('Your daily target is ${caloriesTarget.round()} kcal', style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.spa_outlined, color: Colors.white, size: 54),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                MacroRingChart(consumed: caloriesConsumed, target: caloriesTarget),
                const SizedBox(height: 18),
                MacroBar(
                  label: 'Protein',
                  consumed: mealProvider.proteinForDate(DateTime.now()),
                  target: macros.protein,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(height: 12),
                MacroBar(
                  label: 'Carbs',
                  consumed: mealProvider.carbsForDate(DateTime.now()),
                  target: macros.carbs,
                  color: const Color(0xFF81C784),
                ),
                const SizedBox(height: 12),
                MacroBar(
                  label: 'Fat',
                  consumed: mealProvider.fatForDate(DateTime.now()),
                  target: macros.fat,
                  color: const Color(0xFFFFB300),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onGenerateMealPlan,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Generate My Meal Plan'),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Today', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        _SummaryRow(label: 'Consumed', value: '${caloriesConsumed.round()} kcal'),
                        const Divider(height: 24),
                        _SummaryRow(label: 'Remaining', value: '${remainingCalories.round()} kcal'),
                        const Divider(height: 24),
                        _SummaryRow(label: 'Meals logged', value: '${mealProvider.logsForDate(DateTime.now()).length}'),
                      ],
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyLarge),
        Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      ],
    );
  }
}