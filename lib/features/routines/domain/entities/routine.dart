import 'package:equatable/equatable.dart';

enum RoutineLevel { beginner, intermediate, advanced }
enum RoutineCategory { strength, cardio, mobility, hiit, yoga }

class Routine extends Equatable {
  final String id;
  final String title;
  final String description;
  final RoutineLevel level;
  final RoutineCategory category;
  final int durationMinutes;
  final String emoji;
  final List<Exercise> exercises;
  final bool isCompleted;

  const Routine({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.category,
    required this.durationMinutes,
    required this.emoji,
    required this.exercises,
    this.isCompleted = false,
  });

  String get levelLabel {
    switch (level) {
      case RoutineLevel.beginner:     return 'Principiante';
      case RoutineLevel.intermediate: return 'Intermedio';
      case RoutineLevel.advanced:     return 'Avanzado';
    }
  }

  String get categoryLabel {
    switch (category) {
      case RoutineCategory.strength:  return 'Fuerza';
      case RoutineCategory.cardio:    return 'Cardio';
      case RoutineCategory.mobility:  return 'Movilidad';
      case RoutineCategory.hiit:      return 'HIIT';
      case RoutineCategory.yoga:      return 'Yoga';
    }
  }

  @override
  List<Object?> get props => [id, isCompleted];
}

class Exercise extends Equatable {
  final String name;
  final int sets;
  final String repsOrDuration;
  final int restSeconds;
  final String? videoUrl;

  const Exercise({
    required this.name,
    required this.sets,
    required this.repsOrDuration,
    required this.restSeconds,
    this.videoUrl,
  });

  @override
  List<Object?> get props => [name];
}

// Mock data
final mockRoutines = [
  const Routine(
    id: '1',
    title: 'Tren superior',
    description: 'Pecho, espalda y hombros con enfoque en hipertrofia',
    level: RoutineLevel.intermediate,
    category: RoutineCategory.strength,
    durationMinutes: 45,
    emoji: '🏋️',
    exercises: [
      Exercise(name: 'Press de banca', sets: 4, repsOrDuration: '8–10 reps', restSeconds: 90),
      Exercise(name: 'Jalón al pecho', sets: 4, repsOrDuration: '10–12 reps', restSeconds: 90),
      Exercise(name: 'Press militar', sets: 3, repsOrDuration: '10 reps', restSeconds: 60),
      Exercise(name: 'Remo con barra', sets: 3, repsOrDuration: '10 reps', restSeconds: 60),
    ],
  ),
  const Routine(
    id: '2',
    title: 'Core funcional',
    description: 'Trabajo de abdomen y estabilidad central',
    level: RoutineLevel.beginner,
    category: RoutineCategory.strength,
    durationMinutes: 25,
    emoji: '🧘',
    exercises: [
      Exercise(name: 'Plancha', sets: 3, repsOrDuration: '45 seg', restSeconds: 30),
      Exercise(name: 'Crunch bicicleta', sets: 3, repsOrDuration: '20 reps', restSeconds: 30),
      Exercise(name: 'Elevación de piernas', sets: 3, repsOrDuration: '15 reps', restSeconds: 30),
    ],
  ),
  const Routine(
    id: '3',
    title: 'Cardio HIIT',
    description: 'Intervalos de alta intensidad para quemar grasa',
    level: RoutineLevel.advanced,
    category: RoutineCategory.hiit,
    durationMinutes: 30,
    emoji: '🔥',
    exercises: [
      Exercise(name: 'Burpees', sets: 4, repsOrDuration: '30 seg', restSeconds: 15),
      Exercise(name: 'Mountain climbers', sets: 4, repsOrDuration: '30 seg', restSeconds: 15),
      Exercise(name: 'Jump squats', sets: 4, repsOrDuration: '30 seg', restSeconds: 15),
    ],
  ),
  const Routine(
    id: '4',
    title: 'Tren inferior',
    description: 'Cuádriceps, glúteos e isquios con sentadillas y estocadas',
    level: RoutineLevel.intermediate,
    category: RoutineCategory.strength,
    durationMinutes: 50,
    emoji: '🦵',
    exercises: [
      Exercise(name: 'Sentadilla con barra', sets: 4, repsOrDuration: '8–10 reps', restSeconds: 120),
      Exercise(name: 'Prensa de piernas', sets: 3, repsOrDuration: '12 reps', restSeconds: 90),
      Exercise(name: 'Curl femoral', sets: 3, repsOrDuration: '12 reps', restSeconds: 60),
      Exercise(name: 'Elevación de gemelos', sets: 4, repsOrDuration: '20 reps', restSeconds: 45),
    ],
  ),
  const Routine(
    id: '5',
    title: 'Movilidad matutina',
    description: 'Rutina de movilidad para despertar el cuerpo',
    level: RoutineLevel.beginner,
    category: RoutineCategory.mobility,
    durationMinutes: 20,
    emoji: '🌅',
    exercises: [
      Exercise(name: 'Cat-cow', sets: 2, repsOrDuration: '10 reps', restSeconds: 0),
      Exercise(name: 'Hip circles', sets: 2, repsOrDuration: '30 seg', restSeconds: 0),
      Exercise(name: 'Thoracic rotation', sets: 2, repsOrDuration: '10/lado', restSeconds: 0),
    ],
  ),
];