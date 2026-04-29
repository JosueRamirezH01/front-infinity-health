import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/macro_plan.dart';
import '../providers/macro_provider.dart';
import '../widgets/macro_ring_chart.dart';

class MacroDetailScreen extends ConsumerStatefulWidget {
  const MacroDetailScreen({super.key});

  @override
  ConsumerState<MacroDetailScreen> createState() => _State();
}

class _State extends ConsumerState<MacroDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final planAsync = ref.watch(macroPlanNotifierProvider);
    final daily = ref.watch(dailyMacrosNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Mis macros', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push(AppRoutes.macroCalculator),
            tooltip: 'Recalcular',
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textHint,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Hoy'),
            Tab(text: 'Semana'),
            Tab(text: 'Mi plan'),
          ],
        ),
      ),
      body: planAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (plan) {
          if (plan == null) {
            return _NoPlansState(onSetup: () => context.push(AppRoutes.onboardingPersonal));
          }
          return TabBarView(
            controller: _tab,
            children: [
              _TodayTab(plan: plan, daily: daily),
              _WeekTab(plan: plan),
              _PlanTab(plan: plan),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFoodSheet(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Registrar comida', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  void _showAddFoodSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddFoodSheet(ref: ref),
    );
  }
}

// ── Today Tab ──
class _TodayTab extends StatelessWidget {
  final MacroPlan plan;
  final DailyMacros daily;

  const _TodayTab({required this.plan, required this.daily});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Anillo
          Center(child: MacroRingChart(plan: plan, daily: daily, size: 200)),
          const SizedBox(height: 28),

          // Stats cards
          Row(
            children: [
              _StatCard(label: 'Consumidas', value: '${daily.caloriesConsumed}', unit: 'kcal', color: AppColors.primary),
              const SizedBox(width: 10),
              _StatCard(
                label: 'Restantes',
                value: '${(plan.calories - daily.caloriesConsumed).clamp(0, plan.calories)}',
                unit: 'kcal',
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              _StatCard(
                label: 'Completado',
                value: '${(daily.completionRate(plan) * 100).round()}',
                unit: '%',
                color: AppColors.carbs,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Barras detalle
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Macronutrientes', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                MacroLegendRow(color: AppColors.success70, name: 'Proteína', grams: daily.proteinConsumed, goal: plan.proteinGrams),
                const SizedBox(height: 14),
                MacroLegendRow(color: AppColors.primary90, name: 'Carbohidratos', grams: daily.carbsConsumed, goal: plan.carbsGrams),
                const SizedBox(height: 14),
                MacroLegendRow(color: AppColors.warningRed70, name: 'Grasas', grams: daily.fatsConsumed, goal: plan.fatsGrams),
                const SizedBox(height: 14),
                MacroLegendRow(color: AppColors.primary50, name: 'Agua (ml)', grams: daily.waterMl, goal: 2500),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ── Week Tab ──
class _WeekTab extends StatelessWidget {
  final MacroPlan plan;

  const _WeekTab({required this.plan});

  @override
  Widget build(BuildContext context) {
    final days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    final mockValues = [plan.calories * 0.85, plan.calories * 0.92, plan.calories * 0.6, 0, 0, 0, 0];
    final today = DateTime.now().weekday - 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Calorías por día', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (i) {
                      final pct = plan.calories > 0 ? mockValues[i] / plan.calories : 0.0;
                      final isToday = i == today;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (mockValues[i] > 0)
                                Text('${(mockValues[i] / 1000).toStringAsFixed(1)}k', style: TextStyle(fontSize: 9, color: isToday ? AppColors.primary : AppColors.textHint)),
                              const SizedBox(height: 4),
                              Flexible(
                                child: FractionallySizedBox(
                                  heightFactor: pct > 0 ? pct : 0.05,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isToday ? AppColors.primary : pct > 0 ? AppColors.primary30 : AppColors.border,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(days[i], style: GoogleFonts.poppins(fontSize: 11, color: isToday ? AppColors.primary : AppColors.textHint, fontWeight: isToday ? FontWeight.w700 : FontWeight.w400)),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Promedios semanales
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Promedios semanales', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 16),
                _AvgRow(label: 'Calorías/día', value: '${(plan.calories * 0.79).round()} kcal', pct: 0.79),
                const SizedBox(height: 10),
                _AvgRow(label: 'Proteína/día', value: '${(plan.proteinGrams * 0.79).round()}g', pct: 0.79),
                const SizedBox(height: 10),
                _AvgRow(label: 'Consistencia', value: '3/7 días', pct: 0.43),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvgRow extends StatelessWidget {
  final String label;
  final String value;
  final double pct;

  const _AvgRow({required this.label, required this.value, required this.pct});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 110, child: Text(label, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.border, valueColor: const AlwaysStoppedAnimation(AppColors.primary), minHeight: 8),
          ),
        ),
        const SizedBox(width: 10),
        Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ],
    );
  }
}

// ── Plan Tab ──
class _PlanTab extends StatelessWidget {
  final MacroPlan plan;

  const _PlanTab({required this.plan});

  String _goalLabel(FitnessGoal g) {
    switch (g) {
      case FitnessGoal.loseFat:      return 'Bajar grasa';
      case FitnessGoal.gainMuscle:   return 'Ganar músculo';
      case FitnessGoal.maintain:     return 'Mantener peso';
      case FitnessGoal.performance:  return 'Rendimiento';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Resumen del plan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.primary30, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primary90)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Tu plan activo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.primary90)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
                      child: Text(_goalLabel(plan.goal), style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Center(child: MacroRingChart(plan: plan, size: 150)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    MacroPill(color: AppColors.success30, textColor: AppColors.success, label: 'Proteína', value: '${plan.proteinGrams}g'),
                    const SizedBox(width: 8),
                    MacroPill(color: AppColors.primary50, textColor: const Color(0xFF0C447C), label: 'Carbos', value: '${plan.carbsGrams}g'),
                    const SizedBox(width: 8),
                    MacroPill(color: AppColors.fatsSurface, textColor: const Color(0xFF633806), label: 'Grasas', value: '${plan.fatsGrams}g'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Distribución por comidas
          Container(
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(children: [Text('Distribución por comida', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary))]),
                ),
                ...plan.mealDistribution.map((m) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.restaurant_rounded, color: AppColors.primary, size: 20),
                  title: Text(m.name, style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary)),
                  trailing: Text('${m.calories} kcal', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                )),
                const SizedBox(height: 8),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => context.push(AppRoutes.onboardingPersonal),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Recalcular mis macros'),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// ── No Plan State ──
class _NoPlansState extends StatelessWidget {
  final VoidCallback onSetup;

  const _NoPlansState({required this.onSetup});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🧮', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 20),
            Text('Sin plan configurado', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('Configura tus macros en 3 pasos para empezar a hacer seguimiento', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: onSetup,
              icon: const Icon(Icons.calculate_rounded),
              label: Text('Calcular mis macros', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500),),
            ),
          ],
        ),
      ),
    );
  }
}

//Stat Card
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _StatCard({required this.label, required this.value, required this.unit, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
            Text(unit, style: GoogleFonts.poppins(fontSize: 11, color: color.withValues(alpha: 0.8))),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// Add Food Bottom Sheet
class _AddFoodSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _AddFoodSheet({required this.ref});

  @override
  ConsumerState<_AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends ConsumerState<_AddFoodSheet> {
  final _searchCtrl = TextEditingController();
  int _calories = 300;
  int _protein = 25;
  int _carbs = 30;
  int _fats = 10;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Registrar comida', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchCtrl,
              decoration: const InputDecoration(
                hintText: 'Buscar alimento...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 20),
            // Ingreso rápido manual
            Row(
              children: [
                _MiniInput(label: 'Kcal', value: _calories, onChanged: (v) => setState(() => _calories = v)),
                const SizedBox(width: 8),
                _MiniInput(label: 'Prot g', value: _protein, onChanged: (v) => setState(() => _protein = v)),
                const SizedBox(width: 8),
                _MiniInput(label: 'Carbs g', value: _carbs, onChanged: (v) => setState(() => _carbs = v)),
                const SizedBox(width: 8),
                _MiniInput(label: 'Grasas g', value: _fats, onChanged: (v) => setState(() => _fats = v)),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                widget.ref.read(dailyMacrosNotifierProvider.notifier).addCalories(
                  _calories,
                  protein: _protein,
                  carbs: _carbs,
                  fats: _fats,
                );
                Navigator.pop(context);
              },
              child: const Text('Agregar'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _MiniInput extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _MiniInput({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          TextField(
            keyboardType: TextInputType.number,
            controller: TextEditingController(text: '$value'),
            onChanged: (v) => onChanged(int.tryParse(v) ?? 0),
            decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ],
      ),
    );
  }
}