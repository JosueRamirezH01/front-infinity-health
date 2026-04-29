import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../macros/domain/entities/macro_plan.dart';
import '../../../macros/presentation/providers/macro_provider.dart';
import 'onboarding_scaffold.dart';

class OnboardingActivityScreen extends ConsumerStatefulWidget {
  const OnboardingActivityScreen({super.key});

  @override
  ConsumerState<OnboardingActivityScreen> createState() => _State();
}

class _State extends ConsumerState<OnboardingActivityScreen> {
  ActivityLevel? _level;

  final _levels = [
    _ActivityOption(
      level: ActivityLevel.sedentary,
      icon: Icons.weekend_rounded,
      title: 'Sedentario',
      description: 'Trabajo de escritorio, poco o nada de ejercicio',
      factor: '×1.2',
    ),
    _ActivityOption(
      level: ActivityLevel.light,
      icon: Icons.directions_walk_rounded,
      title: 'Ligero',
      description: 'Ejercicio ligero 1–3 días por semana',
      factor: '×1.375',
    ),
    _ActivityOption(
      level: ActivityLevel.moderate,
      icon: Icons.directions_bike_rounded,
      title: 'Moderado',
      description: 'Ejercicio moderado 3–5 días por semana',
      factor: '×1.55',
    ),
    _ActivityOption(
      level: ActivityLevel.active,
      icon: Icons.fitness_center_rounded,
      title: 'Activo',
      description: 'Ejercicio intenso 6–7 días por semana',
      factor: '×1.725',
    ),
    _ActivityOption(
      level: ActivityLevel.veryActive,
      icon: Icons.sports_rounded,
      title: 'Muy activo',
      description: 'Atleta o trabajo físico muy exigente',
      factor: '×1.9',
    ),
  ];

  Future<void> _calculate() async {
    if (_level == null) return;
    ref.read(onboardingFormProvider.notifier).setActivityLevel(_level!);
    final form = ref.read(onboardingFormProvider);
    await ref.read(macroPlanNotifierProvider.notifier).calculateAndSave(form);
    if (mounted) context.pushReplacement(AppRoutes.macroResult);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(macroPlanNotifierProvider).isLoading;

    return OnboardingScaffold(
      step: 3,
      totalSteps: 3,
      title: 'Nivel de actividad',
      subtitle: 'Usamos tu TDEE para ajustar las calorías con precisión científica',
      onNext: (_level != null && !isLoading) ? _calculate : null,
      nextLabel: isLoading ? 'Calculando...' : 'Calcular mis macros',
      child: Column(
        children: _levels.map((opt) {
          final selected = _level == opt.level;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => setState(() => _level = opt.level),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary30 : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(opt.icon, color: selected ? Colors.white : AppColors.textHint, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(opt.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          const SizedBox(height: 2),
                          Text(opt.description, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        opt.factor,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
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

class _ActivityOption {
  final ActivityLevel level;
  final IconData icon;
  final String title;
  final String description;
  final String factor;

  const _ActivityOption({
    required this.level,
    required this.icon,
    required this.title,
    required this.description,
    required this.factor,
  });
}