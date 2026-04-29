import '../../domain/entities/macro_plan.dart';

class MacroCalculatorUseCase {
  MacroPlan calculate({
    required Gender gender,
    required int age,
    required double weightKg,
    required double heightCm,
    required FitnessGoal goal,
    required ActivityLevel activityLevel,
  }) {
    // BMR con fórmula Mifflin-St Jeor
    final bmr = gender == Gender.male
        ? (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5
        : (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;

    // Factor de actividad
    final activityFactor = _activityFactor(activityLevel);
    final tdee = bmr * activityFactor;

    // Ajuste por objetivo
    final calories = _adjustForGoal(tdee, goal).round();

    // Distribución de macros por objetivo
    final macros = _macroDistribution(
      calories: calories,
      weightKg: weightKg,
      goal: goal,
    );

    return MacroPlan(
      calories: calories,
      proteinGrams: macros['protein']!,
      carbsGrams: macros['carbs']!,
      fatsGrams: macros['fats']!,
      goal: goal,
      activityLevel: activityLevel,
      gender: gender,
      age: age,
      weightKg: weightKg,
      heightCm: heightCm,
    );
  }

  double _activityFactor(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:   return 1.2;
      case ActivityLevel.light:       return 1.375;
      case ActivityLevel.moderate:    return 1.55;
      case ActivityLevel.active:      return 1.725;
      case ActivityLevel.veryActive:  return 1.9;
    }
  }

  double _adjustForGoal(double tdee, FitnessGoal goal) {
    switch (goal) {
      case FitnessGoal.loseFat:      return tdee * 0.80;
      case FitnessGoal.gainMuscle:   return tdee * 1.10;
      case FitnessGoal.maintain:     return tdee;
      case FitnessGoal.performance:  return tdee * 1.05;
    }
  }

  Map<String, int> _macroDistribution({
    required int calories,
    required double weightKg,
    required FitnessGoal goal,
  }) {
    int protein, carbs, fats;

    switch (goal) {
      case FitnessGoal.loseFat:
      // Alta proteína para preservar músculo
        protein = (weightKg * 2.2).round();
        fats = (calories * 0.28 / 9).round();
        carbs = ((calories - (protein * 4) - (fats * 9)) / 4).round();
        break;
      case FitnessGoal.gainMuscle:
      // Balance para anabolismo
        protein = (weightKg * 2.0).round();
        fats = (calories * 0.25 / 9).round();
        carbs = ((calories - (protein * 4) - (fats * 9)) / 4).round();
        break;
      case FitnessGoal.maintain:
        protein = (weightKg * 1.6).round();
        fats = (calories * 0.30 / 9).round();
        carbs = ((calories - (protein * 4) - (fats * 9)) / 4).round();
        break;
      case FitnessGoal.performance:
      // Más carbos para rendimiento
        protein = (weightKg * 1.8).round();
        fats = (calories * 0.22 / 9).round();
        carbs = ((calories - (protein * 4) - (fats * 9)) / 4).round();
        break;
    }

    // Sanity check: carbs no negativo
    if (carbs < 0) carbs = 0;

    return {'protein': protein, 'carbs': carbs, 'fats': fats};
  }
}