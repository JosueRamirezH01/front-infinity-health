import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/provider/auth_provider.dart';
import '../../../macros/domain/entities/macro_plan.dart';
import '../../../macros/presentation/providers/macro_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final planAsync = ref.watch(macroPlanNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Mi perfil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar y nombre
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
              child: Column(
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(color: AppColors.primary30, shape: BoxShape.circle, border: Border.all(color: AppColors.primary70, width: 2.5)),
                    child: Center(
                      child: Text(
                        (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                        style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.name ?? 'Usuario', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(user?.email ?? '', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  // Badges
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Badge(label: '3 días', icon: Icons.local_fire_department_rounded, color: AppColors.fats),
                      const SizedBox(width: 12),
                      _Badge(label: 'Plan activo', icon: Icons.check_circle_rounded, color: AppColors.protein),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Resumen del plan
            planAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (plan) => plan == null
                  ? _SetupCard(onTap: () => context.push(AppRoutes.onboardingPersonal))
                  : _PlanSummaryCard(plan: plan),
            ),
            const SizedBox(height: 16),

            // Opciones del menú
            _MenuSection(
              title: 'Mi plan',
              items: [
                _MenuItem(icon: Icons.calculate_rounded, label: 'Recalcular macros', onTap: () => context.push(AppRoutes.onboardingPersonal)),
                _MenuItem(icon: Icons.history_rounded, label: 'Historial de comidas', onTap: () {}),
                _MenuItem(icon: Icons.emoji_events_rounded, label: 'Mis logros', onTap: () {}),
              ],
            ),
            const SizedBox(height: 12),
            _MenuSection(
              title: 'Configuración',
              items: [
                _MenuItem(icon: Icons.notifications_outlined, label: 'Notificaciones', onTap: () {}),
                _MenuItem(icon: Icons.palette_outlined, label: 'Apariencia', onTap: () {}),
                _MenuItem(icon: Icons.privacy_tip_outlined, label: 'Privacidad', onTap: () {}),
              ],
            ),
            const SizedBox(height: 12),

            // Logout
            Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
              child: ListTile(
                leading: const Icon(Icons.logout_rounded, color: AppColors.error),
                title: const Text('Cerrar sesión', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
                onTap: () async {
                  await ref.read(authStateProvider.notifier).logout();
                  if (context.mounted) context.go(AppRoutes.welcome);
                },
              ),
            ),
            const SizedBox(height: 32),
            Text('Infinity Health v1.0.0', style: TextStyle(fontSize: 12, color: AppColors.textHint)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _Badge({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Text(label, style: GoogleFonts.poppins(fontSize: 12, color: color, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _PlanSummaryCard extends StatelessWidget {
  final MacroPlan plan;

  const _PlanSummaryCard({required this.plan});

  String _goalLabel(FitnessGoal g) {
    switch (g) {
      case FitnessGoal.loseFat:      return '🔥 Bajar grasa';
      case FitnessGoal.gainMuscle:   return '💪 Ganar músculo';
      case FitnessGoal.maintain:     return '⚖️ Mantener peso';
      case FitnessGoal.performance:  return '🏃 Rendimiento';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Plan activo', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const Spacer(),
              Text(_goalLabel(plan.goal), style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MacroStat(label: 'Kcal', value: '${plan.calories}', color: AppColors.primary),
              const SizedBox(width: 8),
              _MacroStat(label: 'Proteína', value: '${plan.proteinGrams}g', color: AppColors.protein),
              const SizedBox(width: 8),
              _MacroStat(label: 'Carbos', value: '${plan.carbsGrams}g', color: AppColors.carbs),
              const SizedBox(width: 8),
              _MacroStat(label: 'Grasas', value: '${plan.fatsGrams}g', color: AppColors.fats),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _SetupCard extends StatelessWidget {
  final VoidCallback onTap;
  const _SetupCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppColors.primary70, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primary30)),
        child: Row(
          children: [
            Expanded(
              child: Text('Configura tu plan de macros para empezar', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
              child: Text('Configurar', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.black87)),
        ),
        Container(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.border),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.black38, size: 22),
      title: Text(label, style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54)),
      trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textHint),
      onTap: onTap,
    );
  }
}