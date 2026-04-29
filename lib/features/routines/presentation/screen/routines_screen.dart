import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/routine.dart';

part 'routines_screen.g.dart';

final routineFilterProvider = StateProvider<RoutineCategory?>((ref) => null);

@riverpod
List<Routine> filteredRoutines(FilteredRoutinesRef ref) {
  final filter = ref.watch(routineFilterProvider);
  if (filter == null) return mockRoutines;
  return mockRoutines.where((r) => r.category == filter).toList();
}

class RoutinesScreen extends ConsumerWidget {
  const RoutinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routines = ref.watch(filteredRoutinesProvider);
    final activeFilter = ref.watch(routineFilterProvider);
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text('Rutinas', style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600),)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filtros horizontales
          SizedBox(
            height: size.height * 0.042,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _FilterChip(
                  label: 'Todos',
                  selected: activeFilter == null,
                  onTap: () => ref.read(routineFilterProvider.notifier).state = null,
                ),
                const SizedBox(width: 8),
                ...RoutineCategory.values.map((cat) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterChip(
                    label: _catLabel(cat),
                    selected: activeFilter == cat,
                    onTap: () => ref.read(routineFilterProvider.notifier).state = cat,
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Rutina destacada del día
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rutina del día', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                _FeaturedRoutineCard(routine: mockRoutines.first),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Lista
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('${routines.length} rutinas disponibles', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: routines.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _RoutineListCard(routine: routines[i]),
            ),
          ),
        ],
      ),
    );
  }

  String _catLabel(RoutineCategory cat) {
    switch (cat) {
      case RoutineCategory.strength: return 'Fuerza';
      case RoutineCategory.cardio:   return 'Cardio';
      case RoutineCategory.mobility: return 'Movilidad';
      case RoutineCategory.hiit:     return 'HIIT';
      case RoutineCategory.yoga:     return 'Yoga';
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}

class _FeaturedRoutineCard extends StatelessWidget {
  final Routine routine;

  const _FeaturedRoutineCard({required this.routine});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/routines/${routine.id}'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                    child: Text(routine.levelLabel, style: GoogleFonts.poppins(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  Text(routine.title, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(routine.description, style: GoogleFonts.poppins(fontSize: 13, color: Colors.white.withValues(alpha: 0.8), height: 1.4)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _InfoChip(icon: Icons.schedule_rounded, text: '${routine.durationMinutes} min'),
                      const SizedBox(width: 10),
                      _InfoChip(icon: Icons.fitness_center_rounded, text: '${routine.exercises.length} ejercicios'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              children: [
                Text(routine.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.play_arrow_rounded, color: AppColors.primary, size: 28),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(text, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _RoutineListCard extends StatelessWidget {
  final Routine routine;

  const _RoutineListCard({required this.routine});

  Color get _levelColor {
    switch (routine.level) {
      case RoutineLevel.beginner:     return AppColors.success;
      case RoutineLevel.intermediate: return AppColors.warning;
      case RoutineLevel.advanced:     return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/routines/${routine.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(color: AppColors.primary50, borderRadius: BorderRadius.circular(14)),
              child: Center(child: Text(routine.emoji, style: GoogleFonts.poppins(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(routine.title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: _levelColor.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                        child: Text(routine.levelLabel, style: GoogleFonts.poppins(fontSize: 11, color: _levelColor, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 6),
                      Text('· ${routine.durationMinutes} min', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(width: 6),
                      Text('· ${routine.exercises.length} ejercicios', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textHint, size: 16),
          ],
        ),
      ),
    );
  }
}