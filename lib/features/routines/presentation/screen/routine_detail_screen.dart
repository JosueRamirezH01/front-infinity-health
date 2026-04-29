import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/routine.dart';

class RoutineDetailScreen extends ConsumerStatefulWidget {
  final String routineId;
  const RoutineDetailScreen({super.key, required this.routineId});

  @override
  ConsumerState<RoutineDetailScreen> createState() => _State();
}

class _State extends ConsumerState<RoutineDetailScreen> {
  bool _started = false;
  int _currentExercise = 0;

  Routine get _routine => mockRoutines.firstWhere(
        (r) => r.id == widget.routineId,
    orElse: () => mockRoutines.first,
  );

  @override
  Widget build(BuildContext context) {
    final routine = _routine;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header con imagen/color
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.primary,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 60),
                    Text(routine.emoji, style: const TextStyle(fontSize: 56)),
                    const SizedBox(height: 8),
                    Text(routine.title, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _WhiteChip(text: routine.levelLabel),
                        const SizedBox(width: 8),
                        _WhiteChip(text: '${routine.durationMinutes} min'),
                        const SizedBox(width: 8),
                        _WhiteChip(text: routine.categoryLabel),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Descripción
                  Text(routine.description, style: TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
                  const SizedBox(height: 24),

                  // Stats rápidos
                  Row(
                    children: [
                      _StatBox(icon: Icons.fitness_center_rounded, label: 'Ejercicios', value: '${routine.exercises.length}'),
                      const SizedBox(width: 10),
                      _StatBox(icon: Icons.schedule_rounded, label: 'Duración', value: '${routine.durationMinutes}m'),
                      const SizedBox(width: 10),
                      _StatBox(icon: Icons.local_fire_department_rounded, label: 'Kcal est.', value: '${routine.durationMinutes * 6}'),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Progreso si está en curso
                  if (_started) ...[
                    _ActiveExerciseBanner(
                      exercise: routine.exercises[_currentExercise],
                      index: _currentExercise,
                      total: routine.exercises.length,
                      onNext: () {
                        if (_currentExercise < routine.exercises.length - 1) {
                          setState(() => _currentExercise++);
                        } else {
                          _showCompleted(context);
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Lista de ejercicios
                  const Text('Ejercicios', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 12),
                  ...routine.exercises.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ExerciseCard(
                      exercise: e.value,
                      index: e.key,
                      isActive: _started && _currentExercise == e.key,
                      isDone: _started && _currentExercise > e.key,
                    ),
                  )),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: _started
              ? OutlinedButton(
            onPressed: () => setState(() { _started = false; _currentExercise = 0; }),
            child: const Text('Pausar rutina'),
          )
              : ElevatedButton.icon(
            onPressed: () => setState(() => _started = true),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Iniciar rutina'),
          ),
        ),
      ),
    );
  }

  void _showCompleted(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            const Text('¡Rutina completada!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Quemaste aprox. ${_routine.durationMinutes * 6} kcal', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () {
            Navigator.pop(context);

            Future.microtask(() {
              if (context.mounted && context.canPop()) {
                context.pop();
              }
            });
            }, child: const Text('Volver')),
        ],
      ),
    );
  }
}

class _WhiteChip extends StatelessWidget {
  final String text;
  const _WhiteChip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatBox({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 6),
            Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
            Text(label, style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _ActiveExerciseBanner extends StatelessWidget {
  final Exercise exercise;
  final int index;
  final int total;
  final VoidCallback onNext;

  const _ActiveExerciseBanner({required this.exercise, required this.index, required this.total, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary30,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary30, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('En curso: ${index + 1}/$total', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.primary90, fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 120),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (index + 1) / total,
                    backgroundColor: AppColors.border,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                    minHeight: 6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(exercise.name, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary90)),
          const SizedBox(height: 4),
          Text('${exercise.sets} series · ${exercise.repsOrDuration} · ${exercise.restSeconds}s descanso',
              style: GoogleFonts.poppins(fontSize: 13, color: AppColors.primary90)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
              child: Text(index < total - 1 ? 'Siguiente ejercicio →' : '¡Finalizar rutina! 🎉'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final int index;
  final bool isActive;
  final bool isDone;

  const _ExerciseCard({required this.exercise, required this.index, required this.isActive, required this.isDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary30 : isDone ? AppColors.surfaceVariant : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.border, width: isActive ? 1.5 : 1),
      ),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: isDone ? AppColors.primary : isActive ? AppColors.primary : AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: isDone
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : Center(child: Text('${index + 1}', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isActive ? Colors.white : AppColors.textHint))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700, color: isActive ? AppColors.primary90 : AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text('${exercise.sets} series · ${exercise.repsOrDuration}', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (exercise.restSeconds > 0)
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 14, color: AppColors.textHint),
                const SizedBox(width: 3),
                Text('${exercise.restSeconds}s', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textHint)),
              ],
            ),
        ],
      ),
    );
  }
}