// lib/features/workout/providers/workout_session_provider.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grindos/data/local/database_provider.dart';
import 'package:grindos/data/repositories/workout_repository.dart';

class SetEntry {
  const SetEntry({
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    required this.isDone,
  });

  final int setNumber;
  final double? weightKg;
  final int? reps;
  final bool isDone;

  SetEntry copyWith({
    int? setNumber,
    double? weightKg,
    int? reps,
    bool? isDone,
    bool clearWeight = false,
    bool clearReps = false,
  }) {
    return SetEntry(
      setNumber: setNumber ?? this.setNumber,
      weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
      reps: clearReps ? null : (reps ?? this.reps),
      isDone: isDone ?? this.isDone,
    );
  }
}

class ExerciseWithSets {
  const ExerciseWithSets({
    required this.exerciseName,
    required this.targetReps,
    required this.targetSets,
    required this.restSeconds,
    required this.sets,
  });

  final String exerciseName;
  final String targetReps;
  final int targetSets;
  final int? restSeconds;
  final List<SetEntry> sets;

  ExerciseWithSets copyWith({
    String? exerciseName,
    String? targetReps,
    int? targetSets,
    int? restSeconds,
    List<SetEntry>? sets,
  }) {
    return ExerciseWithSets(
      exerciseName: exerciseName ?? this.exerciseName,
      targetReps: targetReps ?? this.targetReps,
      targetSets: targetSets ?? this.targetSets,
      restSeconds: restSeconds ?? this.restSeconds,
      sets: sets ?? this.sets,
    );
  }
}

class WorkoutSessionState {
  const WorkoutSessionState({
    required this.sessionType,
    required this.sessionDisplayName,
    required this.exercises,
    required this.isComplete,
    required this.startedAt,
  });

  final String sessionType;
  final String sessionDisplayName;
  final List<ExerciseWithSets> exercises;
  final bool isComplete;
  final DateTime? startedAt;

  bool get hasAnyCompletedSet =>
      exercises.any((exercise) => exercise.sets.any((set) => set.isDone));

  WorkoutSessionState copyWith({
    String? sessionType,
    String? sessionDisplayName,
    List<ExerciseWithSets>? exercises,
    bool? isComplete,
    DateTime? startedAt,
    bool clearStartedAt = false,
  }) {
    return WorkoutSessionState(
      sessionType: sessionType ?? this.sessionType,
      sessionDisplayName: sessionDisplayName ?? this.sessionDisplayName,
      exercises: exercises ?? this.exercises,
      isComplete: isComplete ?? this.isComplete,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
    );
  }
}

class WorkoutSessionController
    extends StateNotifier<AsyncValue<WorkoutSessionState>> {
  WorkoutSessionController(this._repository)
    : super(const AsyncValue.loading()) {
    loadSession();
  }

  final WorkoutRepository _repository;

  Future<void> loadSession() async {
    final sessionType = _sessionTypeForToday();
    final displayName = _sessionDisplayName(sessionType);

    final definitions = await _repository.getExerciseProgram(sessionType);
    final exercises = definitions
        .map(
          (exercise) => ExerciseWithSets(
            exerciseName: exercise.exerciseName,
            targetReps: exercise.targetReps,
            targetSets: exercise.targetSets,
            restSeconds: exercise.restSeconds,
            sets: List<SetEntry>.generate(
              exercise.targetSets,
              (index) => SetEntry(
                setNumber: index + 1,
                weightKg: null,
                reps: null,
                isDone: false,
              ),
            ),
          ),
        )
        .toList(growable: false);

    final isComplete = _computeIsComplete(exercises);
    state = AsyncValue.data(
      WorkoutSessionState(
        sessionType: sessionType,
        sessionDisplayName: displayName,
        exercises: exercises,
        isComplete: isComplete,
        startedAt: DateTime.now(),
      ),
    );
  }

  void updateSetWeight({
    required int exerciseIndex,
    required int setIndex,
    required double? value,
  }) {
    final current = state.value;
    if (current == null) {
      return;
    }

    // Bounds checking to prevent index out of range errors
    if (exerciseIndex < 0 || exerciseIndex >= current.exercises.length) {
      debugPrint('[WorkoutSessionProvider] Invalid exerciseIndex: $exerciseIndex');
      return;
    }
    final targetExercise = current.exercises[exerciseIndex];
    if (setIndex < 0 || setIndex >= targetExercise.sets.length) {
      debugPrint('[WorkoutSessionProvider] Invalid setIndex: $setIndex');
      return;
    }

    final nextExercises = [...current.exercises];
    final nextSets = [...targetExercise.sets];
    nextSets[setIndex] = nextSets[setIndex].copyWith(
      weightKg: value,
      clearWeight: value == null,
    );

    nextExercises[exerciseIndex] = targetExercise.copyWith(sets: nextSets);
    state = AsyncValue.data(
      current.copyWith(
        exercises: nextExercises,
        isComplete: _computeIsComplete(nextExercises),
      ),
    );
  }

  void updateSetReps({
    required int exerciseIndex,
    required int setIndex,
    required int? value,
  }) {
    final current = state.value;
    if (current == null) {
      return;
    }

    // Bounds checking to prevent index out of range errors
    if (exerciseIndex < 0 || exerciseIndex >= current.exercises.length) {
      debugPrint('[WorkoutSessionProvider] Invalid exerciseIndex: $exerciseIndex');
      return;
    }
    final targetExercise = current.exercises[exerciseIndex];
    if (setIndex < 0 || setIndex >= targetExercise.sets.length) {
      debugPrint('[WorkoutSessionProvider] Invalid setIndex: $setIndex');
      return;
    }

    final nextExercises = [...current.exercises];
    final nextSets = [...targetExercise.sets];
    nextSets[setIndex] = nextSets[setIndex].copyWith(
      reps: value,
      clearReps: value == null,
    );

    nextExercises[exerciseIndex] = targetExercise.copyWith(sets: nextSets);
    state = AsyncValue.data(
      current.copyWith(
        exercises: nextExercises,
        isComplete: _computeIsComplete(nextExercises),
      ),
    );
  }

  void toggleSetDone({required int exerciseIndex, required int setIndex}) {
    final current = state.value;
    if (current == null) {
      return;
    }

    // Bounds checking to prevent index out of range errors
    if (exerciseIndex < 0 || exerciseIndex >= current.exercises.length) {
      debugPrint('[WorkoutSessionProvider] Invalid exerciseIndex: $exerciseIndex');
      return;
    }
    final targetExercise = current.exercises[exerciseIndex];
    if (setIndex < 0 || setIndex >= targetExercise.sets.length) {
      debugPrint('[WorkoutSessionProvider] Invalid setIndex: $setIndex');
      return;
    }

    final nextExercises = [...current.exercises];
    final nextSets = [...targetExercise.sets];
    final existing = nextSets[setIndex];
    nextSets[setIndex] = existing.copyWith(isDone: !existing.isDone);
    nextExercises[exerciseIndex] = targetExercise.copyWith(sets: nextSets);

    state = AsyncValue.data(
      current.copyWith(
        exercises: nextExercises,
        isComplete: _computeIsComplete(nextExercises),
      ),
    );
  }

  Future<void> finishSession({
    required String userId,
    String notes = '',
  }) async {
    final current = state.value;
    if (current == null) {
      return;
    }

    final now = DateTime.now();
    final allSets = <WorkoutSetEntryInput>[];
    for (final exercise in current.exercises) {
      for (final set in exercise.sets) {
        allSets.add(
          WorkoutSetEntryInput(
            exerciseName: exercise.exerciseName,
            setNumber: set.setNumber,
            reps: set.reps,
            weightKg: set.weightKg,
            rpe: null,
            isDone: set.isDone,
          ),
        );
      }
    }

    await _repository.completeWorkoutSession(
      WorkoutCompletionInput(
        userId: userId,
        sessionType: current.sessionType,
        sessionDate: DateTime(now.year, now.month, now.day),
        startedAt: current.startedAt,
        completedAt: now,
        notes: notes,
        sets: allSets,
      ),
    );
  }

  static bool _computeIsComplete(List<ExerciseWithSets> exercises) {
    if (exercises.isEmpty) {
      return false;
    }
    return exercises.every(
      (exercise) => exercise.sets.every((set) => set.isDone),
    );
  }

  static String _sessionTypeForToday() {
    switch (DateTime.now().weekday) {
      case DateTime.monday:
        return 'upper_a';
      case DateTime.tuesday:
        return 'lower_a';
      case DateTime.wednesday:
        return 'upper_b';
      case DateTime.thursday:
        return 'lower_b';
      case DateTime.friday:
        return 'upper_c';
      case DateTime.saturday:
        return 'lower_c';
      case DateTime.sunday:
        return 'upper_a';
      default:
        return 'upper_a';
    }
  }

  static String _sessionDisplayName(String sessionType) {
    switch (sessionType) {
      case 'upper_a':
        return 'UPPER A - PUSH';
      case 'upper_b':
        return 'UPPER B - PULL';
      case 'upper_c':
        return 'UPPER C - PUSH';
      case 'lower_a':
        return 'LOWER A - QUADS';
      case 'lower_b':
        return 'LOWER B - POSTERIOR';
      case 'lower_c':
        return 'LOWER C - GLUTE/HAM';
      default:
        return 'WORKOUT';
    }
  }
}

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return WorkoutRepositoryImpl(db);
});

final workoutSessionProvider =
    StateNotifierProvider<
      WorkoutSessionController,
      AsyncValue<WorkoutSessionState>
    >((ref) {
      final repository = ref.watch(workoutRepositoryProvider);
      return WorkoutSessionController(repository);
    });
