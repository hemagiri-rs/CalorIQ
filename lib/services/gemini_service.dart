import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:uuid/uuid.dart';

import '../models/meal_log.dart';
import '../models/meal_plan.dart';
import '../models/user_profile.dart';

class GeminiService {
  GeminiService({required String apiKey}) : _apiKey = apiKey;

  final String _apiKey;
  final Uuid _uuid = const Uuid();

  bool get isConfigured => _apiKey.trim().isNotEmpty && _apiKey != 'YOUR_KEY';

  GenerativeModel _model(String systemPrompt) {
    if (!isConfigured) {
      throw StateError('Add your Gemini API key in lib/config.dart to enable AI features.');
    }
    return GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(systemPrompt),
    );
  }

  Future<MealPlan> generateMealPlan(UserProfile profile) async {
    final prompt = '''
Based on the user's profile, generate a 7-day meal plan with breakfast, lunch, dinner, and one snack per day.
Goal: ${profile.goal.label}
Daily Calories: ${profile.dailyCaloriesTarget.round()} kcal

Return JSON only using this structure:
{
  "days": [
    {
      "dayLabel": "Day 1",
      "meals": [
        {"type": "Breakfast", "name": "...", "calories": 400, "protein": 25, "carbs": 42, "fat": 14},
        {"type": "Lunch", "name": "...", "calories": 500, "protein": 35, "carbs": 50, "fat": 16},
        {"type": "Dinner", "name": "...", "calories": 450, "protein": 30, "carbs": 35, "fat": 18},
        {"type": "Snack", "name": "...", "calories": 180, "protein": 10, "carbs": 15, "fat": 8}
      ]
    }
  ]
}
''';

    final response = await _model(
      'You are a certified nutritionist. Return valid JSON only. Do not wrap the JSON in markdown.',
    ).generateContent([Content.text(prompt)]);
    return MealPlan.fromJson(_decodeMap(response.text));
  }

  Future<MealLog> estimateMeal(String meal) async {
    final prompt = '''
Estimate the calories, protein (g), carbs (g), and fat (g) for: $meal
Return JSON only with fields: meal_name, calories, protein, carbs, fat.
''';

    final response = await _model(
      'You are a nutrition expert. Return valid JSON only. Do not wrap the JSON in markdown.',
    ).generateContent([Content.text(prompt)]);
    final map = _decodeMap(response.text);
    return MealLog(
      id: _uuid.v4(),
      mealName: map['meal_name'] as String? ?? meal,
      calories: (map['calories'] as num?)?.toDouble() ?? 0,
      protein: (map['protein'] as num?)?.toDouble() ?? 0,
      carbs: (map['carbs'] as num?)?.toDouble() ?? 0,
      fat: (map['fat'] as num?)?.toDouble() ?? 0,
      timestamp: DateTime.now(),
      source: 'gemini',
    );
  }

  Map<String, dynamic> _decodeMap(String? rawText) {
    if (rawText == null || rawText.trim().isEmpty) {
      throw const FormatException('Gemini returned an empty response.');
    }
    final cleaned = rawText
        .replaceAll(RegExp(r'```json', caseSensitive: false), '')
        .replaceAll('```', '')
        .trim();
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) {
      throw FormatException('Gemini returned invalid JSON: $rawText');
    }
    final jsonText = cleaned.substring(start, end + 1);
    final decoded = jsonDecode(jsonText);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const FormatException('Gemini response JSON must be an object.');
  }
}