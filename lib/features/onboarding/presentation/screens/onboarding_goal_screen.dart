import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../macros/domain/entities/macro_plan.dart';
import '../../../macros/presentation/providers/macro_provider.dart';
import 'onboarding_scaffold.dart';

class OnboardingGoalScreen extends ConsumerStatefulWidget {
  const OnboardingGoalScreen({super.key});

  @override
  ConsumerState<OnboardingGoalScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingGoalScreen> {
  FitnessGoal? _goal;

  final _goals = [
    _GoalOption(
      goal: FitnessGoal.loseFat,
      emoji: '🔥',
      title: 'Bajar grasa',
      description: 'Déficit calórico con alta proteína para preservar músculo',
      color: const Color(0xFFFFF0E6),
      borderColor: const Color(0xFFFF7A3D),
    ),
    _GoalOption(
      goal: FitnessGoal.gainMuscle,
      emoji: '💪',
      title: 'Ganar músculo',
      description: 'Superávit moderado con macros optimizados para anabolismo',
      color: AppColors.success30,
      borderColor: AppColors.success70,
    ),
    _GoalOption(
      goal: FitnessGoal.maintain,
      emoji: '⚖️',
      title: 'Mantener peso',
      description: 'Balance calórico para mantener composición corporal actual',
      color: const Color(0xFFE8F0FB),
      borderColor: AppColors.carbs,
    ),
    _GoalOption(
      goal: FitnessGoal.performance,
      emoji: '🏃',
      title: 'Rendimiento',
      description: 'Más carbohidratos para energía y recuperación deportiva',
      color: AppColors.warningOrange30,
      borderColor: AppColors.warningOrange70,
    ),
  ];

  void _next() {
    if (_goal == null) return;
    ref.read(onboardingFormProvider.notifier).setGoal(_goal!);
    context.push(AppRoutes.onboardingActivity);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: 2,
      totalSteps: 3,
      title: '¿Cuál es tu objetivo?',
      subtitle: 'Ajustamos tus calorías y distribución de macros según tu meta',
      onNext: _goal != null ? _next : null,
      child: Column(
        children: _goals.map((opt) {
          final selected = _goal == opt.goal;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () => setState(() => _goal = opt.goal),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: selected ? opt.color : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? opt.borderColor : AppColors.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(opt.emoji, style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: selected ? AppColors.textPrimary : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            opt.description,
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? opt.borderColor : Colors.transparent,
                        border: Border.all(
                          color: selected ? opt.borderColor : AppColors.border,
                          width: 2,
                        ),
                      ),
                      child: selected
                          ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _GoalOption {
  final FitnessGoal goal;
  final String emoji;
  final String title;
  final String description;
  final Color color;
  final Color borderColor;

  const _GoalOption({
    required this.goal,
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
    required this.borderColor,
  });
}