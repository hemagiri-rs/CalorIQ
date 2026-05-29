enum FitnessGoal { loseWeight, gainMuscle, maintain }

extension FitnessGoalLabel on FitnessGoal {
  String get label {
    switch (this) {
      case FitnessGoal.loseWeight:
        return 'Lose Weight';
      case FitnessGoal.gainMuscle:
        return 'Gain Muscle';
      case FitnessGoal.maintain:
        return 'Maintain';
    }
  }

  String get storageValue => name;

  static FitnessGoal fromStorage(String value) {
    return FitnessGoal.values.firstWhere(
      (goal) => goal.name == value,
      orElse: () => FitnessGoal.maintain,
    );
  }
}

class MacroTargets {
  const MacroTargets({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final double protein;
  final double carbs;
  final double fat;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      };

  factory MacroTargets.fromJson(Map<String, dynamic> json) {
    return MacroTargets(
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0,
    );
  }
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.age,
    required this.weightKg,
    required this.heightCm,
    required this.goal,
  });

  final String name;
  final int age;
  final double weightKg;
  final double heightCm;
  final FitnessGoal goal;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'age': age,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'goal': goal.storageValue,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String? ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0,
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 0,
      goal: FitnessGoalLabel.fromStorage(json['goal'] as String? ?? 'maintain'),
    );
  }

  double get baseBmr {
    final male = 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
    final female = 10 * weightKg + 6.25 * heightCm - 5 * age - 161;
    return (male + female) / 2;
  }

  double get activityAdjustedCalories => baseBmr * 1.45;

  double get dailyCaloriesTarget {
    switch (goal) {
      case FitnessGoal.loseWeight:
        return activityAdjustedCalories * 0.85;
      case FitnessGoal.gainMuscle:
        return activityAdjustedCalories * 1.15;
      case FitnessGoal.maintain:
        return activityAdjustedCalories;
    }
  }

  MacroTargets get macroTargets {
    final protein = weightKg * 1.6;
    final fat = weightKg * 0.8;
    final caloriesForProteinAndFat = (protein * 4) + (fat * 9);
    final remainingCalories = (dailyCaloriesTarget - caloriesForProteinAndFat).clamp(0, double.infinity);
    final carbs = remainingCalories / 4;
    return MacroTargets(
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
  }
}