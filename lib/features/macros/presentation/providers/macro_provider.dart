import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../auth/presentation/provider/auth_provider.dart';
import '../../domain/entities/macro_plan.dart';
import '../../domain/usecases/macro_calculator_usecase.dart';

part 'macro_provider.g.dart';

// ── Onboarding form state ──
class OnboardingFormState {
  final Gender? gender;
  final int? age;
  final double? weightKg;
  final double? heightCm;
  final FitnessGoal? goal;
  final ActivityLevel? activityLevel;

  const OnboardingFormState({
    this.gender,
    this.age,
    this.weightKg,
    this.heightCm,
    this.goal,
    this.activityLevel,
  });

  bool get isPersonalComplete =>
      gender != null && age != null && weightKg != null && heightCm != null;

  bool get isGoalComplete => goal != null;

  bool get isActivityComplete => activityLevel != null;

  bool get isComplete => isPersonalComplete && isGoalComplete && isActivityComplete;

  OnboardingFormState copyWith({
    Gender? gender,
    int? age,
    double? weightKg,
    double? heightCm,
    FitnessGoal? goal,
    ActivityLevel? activityLevel,
  }) => OnboardingFormState(
    gender: gender ?? this.gender,
    age: age ?? this.age,
    weightKg: weightKg ?? this.weightKg,
    heightCm: heightCm ?? this.heightCm,
    goal: goal ?? this.goal,
    activityLevel: activityLevel ?? this.activityLevel,
  );
}

@Riverpod(keepAlive: true)
class OnboardingForm extends _$OnboardingForm {
  @override
  OnboardingFormState build() => const OnboardingFormState();

  void setGender(Gender g) => state = state.copyWith(gender: g);
  void setAge(int a) => state = state.copyWith(age: a);
  void setWeight(double w) => state = state.copyWith(weightKg: w);
  void setHeight(double h) => state = state.copyWith(heightCm: h);
  void setGoal(FitnessGoal g) => state = state.copyWith(goal: g);
  void setActivityLevel(ActivityLevel a) => state = state.copyWith(activityLevel: a);
}

// ── Macro Plan Provider ──
@riverpod
class MacroPlanNotifier extends _$MacroPlanNotifier {
  static const _key = 'macro_plan';

  @override
  Future<MacroPlan?> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final json = prefs.getString(_key);
    if (json == null) return null;
    return _fromJson(jsonDecode(json));
  }

  Future<void> calculateAndSave(OnboardingFormState form) async {
    if (!form.isComplete) return;
    state = const AsyncLoading();

    final usecase = MacroCalculatorUseCase();
    final plan = usecase.calculate(
      gender: form.gender!,
      age: form.age!,
      weightKg: form.weightKg!,
      heightCm: form.heightCm!,
      goal: form.goal!,
      activityLevel: form.activityLevel!,
    );

    final prefs = await ref.read(sharedPreferencesProvider.future);
    await prefs.setString(_key, jsonEncode(_toJson(plan)));

    await ref.read(authStateProvider.notifier).setMacroPlanSaved();

    state = AsyncData(plan);
  }

  Map<String, dynamic> _toJson(MacroPlan p) => {
    'calories': p.calories,
    'protein': p.proteinGrams,
    'carbs': p.carbsGrams,
    'fats': p.fatsGrams,
    'goal': p.goal.index,
    'activity': p.activityLevel.index,
    'gender': p.gender.index,
    'age': p.age,
    'weight': p.weightKg,
    'height': p.heightCm,
  };

  MacroPlan _fromJson(Map<String, dynamic> j) => MacroPlan(
    calories: j['calories'],
    proteinGrams: j['protein'],
    carbsGrams: j['carbs'],
    fatsGrams: j['fats'],
    goal: FitnessGoal.values[j['goal']],
    activityLevel: ActivityLevel.values[j['activity']],
    gender: Gender.values[j['gender']],
    age: j['age'],
    weightKg: j['weight'],
    heightCm: j['height'],
  );
}

// ── Daily Macros Provider ──
@riverpod
class DailyMacrosNotifier extends _$DailyMacrosNotifier {
  @override
  DailyMacros build() => DailyMacros.empty();

  void addCalories(int cal, {int protein = 0, int carbs = 0, int fats = 0}) {
    state = DailyMacros(
      caloriesConsumed: state.caloriesConsumed + cal,
      proteinConsumed: state.proteinConsumed + protein,
      carbsConsumed: state.carbsConsumed + carbs,
      fatsConsumed: state.fatsConsumed + fats,
      waterMl: state.waterMl,
      date: state.date,
    );
  }

  void addWater(int ml) {
    state = DailyMacros(
      caloriesConsumed: state.caloriesConsumed,
      proteinConsumed: state.proteinConsumed,
      carbsConsumed: state.carbsConsumed,
      fatsConsumed: state.fatsConsumed,
      waterMl: state.waterMl + ml,
      date: state.date,
    );
  }
}