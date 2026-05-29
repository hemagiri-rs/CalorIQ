class MealPlan {
  MealPlan({required this.days});

  final List<MealPlanDay> days;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'days': days.map((day) => day.toJson()).toList(),
      };

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    final rawDays = (json['days'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(MealPlanDay.fromJson)
        .toList();
    return MealPlan(days: rawDays);
  }
}

class MealPlanDay {
  MealPlanDay({required this.dayLabel, required this.meals});

  final String dayLabel;
  final List<MealPlanMeal> meals;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'dayLabel': dayLabel,
        'meals': meals.map((meal) => meal.toJson()).toList(),
      };

  factory MealPlanDay.fromJson(Map<String, dynamic> json) {
    final rawMeals = (json['meals'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(MealPlanMeal.fromJson)
        .toList();
    return MealPlanDay(
      dayLabel: json['dayLabel'] as String? ?? json['day'] as String? ?? 'Day',
      meals: rawMeals,
    );
  }
}

class MealPlanMeal {
  MealPlanMeal({
    required this.type,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final String type;
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': type,
        'name': name,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  factory MealPlanMeal.fromJson(Map<String, dynamic> json) {
    return MealPlanMeal(
      type: json['type'] as String? ?? 'Meal',
      name: json['name'] as String? ?? '',
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
    );
  }
}