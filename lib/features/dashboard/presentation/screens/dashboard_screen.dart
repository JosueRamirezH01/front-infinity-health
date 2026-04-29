import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/provider/auth_provider.dart';
import '../../../macros/domain/entities/macro_plan.dart';
import '../../../macros/presentation/providers/macro_provider.dart';
import '../../../macros/presentation/widgets/macro_ring_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final planAsync = ref.watch(macroPlanNotifierProvider);
    final daily = ref.watch(dailyMacrosNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.invalidate(macroPlanNotifierProvider),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),//TextStyle(fontSize: 13, color: AppColors.textSecondary, fontFamily: AppColors.fontBody),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.name ?? 'Usuario',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.profile),
                        child: Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.primary30,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary70, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary90),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ── Streak semanal ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _WeekStreak(),
                ),
                const SizedBox(height: 20),

                // ── Macros del día ──
                planAsync.when(
                  loading: () => const _MacrosCardSkeleton(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (plan) => plan == null
                      ? _MacrosSetupBanner(onTap: () => context.push(AppRoutes.onboardingPersonal))
                      : _MacrosDayCard(plan: plan, daily: daily),
                ),
                const SizedBox(height: 20),

                // ── Acceso rápido ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _QuickCard(
                        icon: Icons.donut_large_rounded,
                        label: 'Macros',
                        color: AppColors.success,
                        onTap: () => context.go(AppRoutes.macros),
                      ),
                      const SizedBox(width: 12),
                      _QuickCard(
                        icon: Icons.play_circle_rounded,
                        label: 'Rutinas',
                        color: AppColors.primary,
                        onTap: () => context.go(AppRoutes.routines),
                      ),
                      const SizedBox(width: 12),
                      _QuickCard(
                        icon: Icons.calculate_rounded,
                        label: 'Recalcular',
                        color: AppColors.warningRed90,
                        onTap: () => context.push(AppRoutes.onboardingPersonal),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Text('Rutinas de hoy', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.routines),
                        child: Text('Ver todas', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    children: const [
                      _RoutineCard(title: 'Tren superior', duration: '45 min', level: 'Intermedio', emoji: '🏋️'),
                      SizedBox(width: 12),
                      _RoutineCard(title: 'Core funcional', duration: '25 min', level: 'Principiante', emoji: '🧘'),
                      SizedBox(width: 12),
                      _RoutineCard(title: 'Cardio HIIT', duration: '30 min', level: 'Avanzado', emoji: '🔥'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días 👋';
    if (hour < 18) return 'Buenas tardes 👋';
    return 'Buenas noches 👋';
  }
}

// Week Streak
class _WeekStreak extends StatelessWidget {
  final List<String> _days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  _WeekStreak();

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday - 1;
    return Row(
      children: List.generate(7, (i) {
        final done = i < today;
        final isToday = i == today;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              children: [
                Text(_days[i], style: TextStyle(fontSize: 11, color: isToday ? AppColors.primary90 : AppColors.textHint, fontWeight: isToday ? FontWeight.w700 : FontWeight.w400)),
                const SizedBox(height: 4),
                Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.primary : isToday ? AppColors.primary70 : AppColors.primary30,
                    border: isToday ? Border.all(color: AppColors.primary90, width: 2) : null,
                  ),
                  child: done ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

// Macros Day Card
class _MacrosDayCard extends StatelessWidget {
  final MacroPlan plan;
  final DailyMacros daily;

  const _MacrosDayCard({required this.plan, required this.daily});

  @override
  Widget build(BuildContext context) {
    final pct = daily.completionRate(plan);
    final remaining = plan.calories - daily.caloriesConsumed;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Calorías de hoy', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${daily.caloriesConsumed}',
                              style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            ),
                            TextSpan(
                              text: ' / ${plan.calories}',
                              style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        remaining > 0 ? '$remaining kcal restantes' : '¡Meta completada! 🎉',
                        style: GoogleFonts.poppins(fontSize: 13, color: remaining > 0 ? AppColors.textSecondary : AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                MacroRingChart(plan: plan, daily: daily, size: 90),
              ],
            ),
            const SizedBox(height: 16),
            // Barras de macros
            _MacroBar(label: 'Proteína', consumed: daily.proteinConsumed, goal: plan.proteinGrams, color: AppColors.success70),
            const SizedBox(height: 8),
            _MacroBar(label: 'Carbos', consumed: daily.carbsConsumed, goal: plan.carbsGrams, color: AppColors.primary90),
            const SizedBox(height: 8),
            _MacroBar(label: 'Grasas', consumed: daily.fatsConsumed, goal: plan.fatsGrams, color: AppColors.warningRed70),
            const SizedBox(height: 16),
            // Agua
            Row(
              children: [
                const Icon(Icons.water_drop_rounded, color: AppColors.carbs, size: 18),
                const SizedBox(width: 6),
                Text('Agua', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                const Spacer(),
                Text('${(daily.waterMl / 1000).toStringAsFixed(1)}L / 2.5L', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  final String label;
  final int consumed;
  final int goal;
  final Color color;

  const _MacroBar({required this.label, required this.consumed, required this.goal, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;
    return Row(
      children: [
        SizedBox(width: 70, child: Text(label, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary))),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 60,
          child: Text('$consumed/$goal g', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary), textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

// Setup Banner (sin plan)
class _MacrosSetupBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _MacrosSetupBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primary90],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Configura tus macros', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('Calcula tu plan personalizado con IA en 3 pasos', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70, height: 1.4)),
                    const SizedBox(height: 16),
                    const _StartChip(),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const Text('🧮', style: TextStyle(fontSize: 48)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartChip extends StatelessWidget {
  const _StartChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Comenzar', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
          SizedBox(width: 4),
          Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 16),
        ],
      ),
    );
  }
}

// Skeleton loading
class _MacrosCardSkeleton extends StatelessWidget {
  const _MacrosCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        height: 180,
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

//  Quick card
class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(label, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

// Routine mini card
class _RoutineCard extends StatelessWidget {
  final String title;
  final String duration;
  final String level;
  final String emoji;

  const _RoutineCard({required this.title, required this.duration, required this.level, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(AppRoutes.routines),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const Spacer(),
            Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 12, color: AppColors.textHint),
                const SizedBox(width: 3),
                Text(duration, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary30,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(level, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.primary90, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}