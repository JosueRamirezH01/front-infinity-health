import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/macro_plan.dart';
import '../providers/macro_provider.dart';
import '../widgets/macro_ring_chart.dart';

class MacroResultScreen extends ConsumerWidget{
  const MacroResultScreen({super.key});

  String _goalLabel(FitnessGoal g) {
    switch (g) {
      case FitnessGoal.loseFat:      return '🔥 Bajar grasa';
      case FitnessGoal.gainMuscle:   return '💪 Ganar músculo';
      case FitnessGoal.maintain:     return '⚖️ Mantener peso';
      case FitnessGoal.performance:  return '🏃 Rendimiento';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(macroPlanNotifierProvider);

    return planAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      ),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (plan) {
        if (plan == null) return const SizedBox.shrink();
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary70,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _goalLabel(plan.goal),
                          style: const TextStyle(fontSize: 13, color: AppColors.primary90, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Tu plan de macros', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                  const SizedBox(height: 6),
                  Text('Calculado con la fórmula Mifflin-St Jeor', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 32),

                  // Anillo central
                  Center(child: MacroRingChart(plan: plan, size: 180)),
                  const SizedBox(height: 32),

                  // Pills de macros
                  Row(
                    children: [
                      MacroPill(
                        color: AppColors.protein,
                        textColor: AppColors.primary90,
                        label: 'Proteína',
                        value: '${plan.proteinGrams}g',
                      ),
                      const SizedBox(width: 10),
                      MacroPill(
                        color: AppColors.carbsSurface,
                        textColor: const Color(0xFF0C447C),
                        label: 'Carbos',
                        value: '${plan.carbsGrams}g',
                      ),
                      const SizedBox(width: 10),
                      MacroPill(
                        color: AppColors.fatsSurface,
                        textColor: const Color(0xFF633806),
                        label: 'Grasas',
                        value: '${plan.fatsGrams}g',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Distribución por comida
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Row(
                            children: [
                              const Text('Distribución por comida', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(8)),
                                child: Text('5 tomas', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              ),
                            ],
                          ),
                        ),
                        ...plan.mealDistribution.map((meal) => _MealRow(meal: meal, totalCal: plan.calories)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Tips
                  _TipCard(
                    icon: Icons.water_drop_rounded,
                    color: AppColors.carbs,
                    title: 'Hidratación',
                    body: 'Bebe al menos ${(plan.weightKg * 0.035).toStringAsFixed(1)}L de agua diarios',
                  ),
                  const SizedBox(height: 10),
                  _TipCard(
                    icon: Icons.schedule_rounded,
                    color: AppColors.fats,
                    title: 'Distribución proteica',
                    body: 'Distribuye ${plan.proteinGrams}g de proteína en las 5 comidas para mejor síntesis muscular',
                  ),
                  const SizedBox(height: 32),

                  // CTA
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.dashboard),
                    child: const Text('Empezar mi plan'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.go(AppRoutes.onboardingPersonal),
                    child: const Text('Recalcular con otros datos'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MealRow extends StatelessWidget {
  final MealDistribution meal;
  final int totalCal;

  const _MealRow({required this.meal, required this.totalCal});

  @override
  Widget build(BuildContext context) {
    final pct = meal.calories / totalCal;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              Text(meal.name, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary)),
              const Spacer(),
              Text(
                '${meal.calories} kcal',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.border,
              valueColor:  AlwaysStoppedAnimation(AppColors.primary30),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _TipCard({required this.icon, required this.color, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(body, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}