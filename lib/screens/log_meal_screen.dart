import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/meal_log.dart';
import '../providers/meal_provider.dart';
import '../services/gemini_service.dart';
import '../widgets/meal_card.dart';

class LogMealScreen extends StatefulWidget {
  const LogMealScreen({super.key});

  @override
  State<LogMealScreen> createState() => _LogMealScreenState();
}

class _LogMealScreenState extends State<LogMealScreen> {
  final _controller = TextEditingController();
  bool _loading = false;
  MealLog? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final meal = _controller.text.trim();
    if (meal.isEmpty) {
      return;
    }

    setState(() {
      _loading = true;
      _result = null;
    });

    try {
      final service = context.read<GeminiService>();
      final mealProvider = context.read<MealProvider>();
      final log = await service.estimateMeal(meal);
      await mealProvider.saveMeal(log);
      if (!mounted) {
        return;
      }
      setState(() {
        _result = log;
        _controller.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Meal logged successfully.')));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not log meal: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Log Meal', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'Describe what you ate and NutriAI will estimate the macros, then save it locally.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _controller,
                      minLines: 3,
                      maxLines: 5,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Meal description',
                        hintText: 'Example: 2 chapatis with dal and salad',
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                              )
                            : const Text('Estimate and Save'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              MealCard(
                title: _result!.mealName,
                subtitle: 'Logged just now',
                calories: _result!.calories,
                protein: _result!.protein,
                carbs: _result!.carbs,
                fat: _result!.fat,
                highlightColor: const Color(0xFFE8F5E9),
              ),
            ],
          ],
        ),
      ),
    );
  }
}