import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/meal_log.dart';
import '../models/meal_plan.dart';

class MealProvider extends ChangeNotifier {
  static const String _logsKey = 'meal_logs';
  static const String _planKey = 'latest_meal_plan';
  static const String _selectedDayKey = 'selected_day_key';

  final Uuid _uuid = const Uuid();

  List<MealLog> _logs = <MealLog>[];
  MealPlan? _mealPlan;
  DateTime _selectedDate = DateTime.now();
  bool _loading = true;

  List<MealLog> get logs => List<MealLog>.unmodifiable(_logs);
  MealPlan? get mealPlan => _mealPlan;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _loading;

  Future<void> load() async {
    _loading = true;
    final prefs = await SharedPreferences.getInstance();

    final rawLogs = prefs.getStringList(_logsKey) ?? <String>[];
    _logs = rawLogs
        .map((raw) => MealLog.fromJson(jsonDecode(raw) as Map<String, dynamic>))
        .toList()
      ..sort((left, right) => right.timestamp.compareTo(left.timestamp));

    final rawPlan = prefs.getString(_planKey);
    if (rawPlan != null) {
      _mealPlan = MealPlan.fromJson(jsonDecode(rawPlan) as Map<String, dynamic>);
    }

    final selectedDayRaw = prefs.getString(_selectedDayKey);
    if (selectedDayRaw != null) {
      _selectedDate = DateTime.tryParse(selectedDayRaw) ?? DateTime.now();
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> saveMeal(MealLog meal) async {
    _logs = <MealLog>[meal, ..._logs]
      ..sort((left, right) => right.timestamp.compareTo(left.timestamp));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _logsKey,
      _logs.map((mealLog) => jsonEncode(mealLog.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> logPlannedMeal(MealPlanMeal meal, {required String dayLabel}) async {
    await saveMeal(
      MealLog(
        id: _uuid.v4(),
        mealName: '$dayLabel · ${meal.type}: ${meal.name}',
        calories: meal.calories,
        protein: meal.protein,
        carbs: meal.carbs,
        fat: meal.fat,
        timestamp: DateTime.now(),
        source: 'plan',
      ),
    );
  }

  Future<void> deleteMeal(String id) async {
    _logs = _logs.where((meal) => meal.id != id).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _logsKey,
      _logs.map((mealLog) => jsonEncode(mealLog.toJson())).toList(),
    );
    notifyListeners();
  }

  Future<void> saveMealPlan(MealPlan plan) async {
    _mealPlan = plan;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_planKey, jsonEncode(plan.toJson()));
    notifyListeners();
  }

  Future<void> setSelectedDate(DateTime date) async {
    _selectedDate = DateTime(date.year, date.month, date.day);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedDayKey, _selectedDate.toIso8601String());
    notifyListeners();
  }

  List<MealLog> logsForDate(DateTime date) {
    final key = dayKeyFromDate(date);
    return _logs.where((meal) => meal.dayKey == key).toList();
  }

  List<MealLog> logsForSelectedDate() => logsForDate(_selectedDate);

  double caloriesForDate(DateTime date) {
    return logsForDate(date).fold<double>(0, (total, meal) => total + meal.calories);
  }

  double caloriesForToday() => caloriesForDate(DateTime.now());

  double proteinForDate(DateTime date) {
    return logsForDate(date).fold<double>(0, (total, meal) => total + meal.protein);
  }

  double carbsForDate(DateTime date) {
    return logsForDate(date).fold<double>(0, (total, meal) => total + meal.carbs);
  }

  double fatForDate(DateTime date) {
    return logsForDate(date).fold<double>(0, (total, meal) => total + meal.fat);
  }

  List<DateTime> lastSevenDays() {
    final today = DateTime.now();
    return List<DateTime>.generate(7, (index) {
      final date = today.subtract(Duration(days: 6 - index));
      return DateTime(date.year, date.month, date.day);
    });
  }

  List<double> weeklyCalories() {
    return lastSevenDays().map(caloriesForDate).toList();
  }

  Map<String, double> weeklyMacroAverages() {
    final dates = lastSevenDays();
    final days = dates.length.toDouble();
    return <String, double>{
      'Protein': dates.fold<double>(0, (total, date) => total + proteinForDate(date)) / days,
      'Carbs': dates.fold<double>(0, (total, date) => total + carbsForDate(date)) / days,
      'Fat': dates.fold<double>(0, (total, date) => total + fatForDate(date)) / days,
    };
  }
}