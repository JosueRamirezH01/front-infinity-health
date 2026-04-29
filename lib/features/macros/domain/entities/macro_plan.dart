import 'package:equatable/equatable.dart';

enum FitnessGoal { loseFat, gainMuscle, maintain, performance }
enum ActivityLevel { sedentary, light, moderate, active, veryActive }
enum Gender { male, female }

class MacroPlan extends Equatable {
  final int calories;
  final int proteinGrams;
  final int carbsGrams;
  final int fatsGrams;
  final FitnessGoal goal;
  final ActivityLevel activityLevel;
  final Gender gender;
  final int age;
  final double weightKg;
  final double heightCm;

  const MacroPlan({
    required this.calories,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatsGrams,
    required this.goal,
    required this.activityLevel,
    required this.gender,
    required this.age,
    required this.weightKg,
    required this.heightCm,
  });

  // Porcentajes para gráfica
  double get proteinPct => (proteinGrams * 4) / calories;
  double get carbsPct => (carbsGrams * 4) / calories;
  double get fatsPct => (fatsGrams * 9) / calories;

  // Calorias por comida (5 tomas)
  List<MealDistribution> get mealDistribution => [
    MealDistribution('Desayuno', (calories * 0.25).round()),
    MealDistribution('Snack AM', (calories * 0.10).round()),
    MealDistribution('Almuerzo', (calories * 0.30).round()),
    MealDistribution('Snack PM', (calories * 0.10).round()),
    MealDistribution('Cena', (calories * 0.25).round()),
  ];

  @override
  List<Object?> get props => [calories, proteinGrams, carbsGrams, fatsGrams];
}

class MealDistribution extends Equatable {
  final String name;
  final int calories;
  const MealDistribution(this.name, this.calories);

  @override
  List<Object?> get props => [name, calories];
}

// Entidad para seguimiento diario
class DailyMacros extends Equatable {
  final int caloriesConsumed;
  final int proteinConsumed;
  final int carbsConsumed;
  final int fatsConsumed;
  final int waterMl;
  final DateTime date;

  const DailyMacros({
    required this.caloriesConsumed,
    required this.proteinConsumed,
    required this.carbsConsumed,
    required this.fatsConsumed,
    required this.waterMl,
    required this.date,
  });

  static DailyMacros empty() => DailyMacros(
    caloriesConsumed: 0,
    proteinConsumed: 0,
    carbsConsumed: 0,
    fatsConsumed: 0,
    waterMl: 0,
    date: DateTime.now(),
  );

  double completionRate(MacroPlan plan) =>
      (caloriesConsumed / plan.calories).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [date, caloriesConsumed, proteinConsumed];
}