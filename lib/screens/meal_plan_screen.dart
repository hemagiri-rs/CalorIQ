import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_plan.dart';
import '../models/user_profile.dart';
import '../providers/meal_provider.dart';
import '../providers/user_provider.dart';
import '../services/gemini_service.dart';
import '../widgets/meal_card.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  MealPlanScreenState createState() => MealPlanScreenState();
}

class MealPlanScreenState extends State<MealPlanScreen> {
  bool _generating = false;
  String? _error;

  Future<void> generateMealPlan() async {
    final userProvider = context.read<UserProvider>();
    final mealProvider = context.read<MealProvider>();
    final service = context.read<GeminiService>();
    final profile = userProvider.profile;
    if (profile == null) {
      return;
    }

    setState(() {
      _generating = true;
      _error = null;
    });

    try {
      final plan = await service.generateMealPlan(profile);
      await mealProvider.saveMealPlan(plan);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meal plan generated successfully.')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not generate meal plan: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _generating = false;
        });
      }
    }
  }

  Future<void> _logMeal(MealPlanDay day, MealPlanMeal meal) async {
    await context.read<MealProvider>().logPlannedMeal(meal, dayLabel: day.dayLabel);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${meal.type} logged from ${day.dayLabel}.')));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, MealProvider>(
      builder: (context, userProvider, mealProvider, _) {
        final profile = userProvider.profile!;
        final plan = mealProvider.mealPlan;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Meal Plan', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'AI-generated meals tailored to ${profile.goal.label.toLowerCase()} and ${profile.dailyCaloriesTarget.round()} kcal per day.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _generating ? null : generateMealPlan,
                  icon: _generating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Generate 7-Day Meal Plan'),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: const Color(0xFFFFF3E0),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(_error!),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                if (!context.read<GeminiService>().isConfigured)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: Text('Add your Gemini API key in lib/config.dart to enable meal plan generation.'),
                    ),
                  ),
                if (plan == null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text('No meal plan yet. Tap generate to build a full week plan.', style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  )
                else
                  ...plan.days.map(
                    (day) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Card(
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          title: Text(day.dayLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${day.meals.length} meals planned'),
                          children: day.meals
                              .map(
                                (meal) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: MealCard(
                                    title: meal.name,
                                    subtitle: meal.type,
                                    calories: meal.calories,
                                    protein: meal.protein,
                                    carbs: meal.carbs,
                                    fat: meal.fat,
                                    onTap: () => _logMeal(day, meal),
                                  ),
                                ),
                              )
                              .toList(),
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