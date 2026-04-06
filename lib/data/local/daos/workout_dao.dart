// lib/data/local/daos/workout_dao.dart
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class ExerciseProgramRow {
  const ExerciseProgramRow({
    required this.id,
    required this.sessionType,
    required this.exerciseName,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
    required this.sortOrder,
  });

  final String id;
  final String sessionType;
  final String exerciseName;
  final int targetSets;
  final String targetReps;
  final int? restSeconds;
  final int sortOrder;
}

class WorkoutSetLogInput {
  const WorkoutSetLogInput({
    required this.exerciseName,
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    this.rpe,
  });

  final String exerciseName;
  final int setNumber;
  final int? reps;
  final double? weightKg;
  final int? rpe;
}

class WorkoutSessionWriteInput {
  const WorkoutSessionWriteInput({
    required this.userId,
    required this.sessionType,
    required this.sessionDate,
    required this.startedAt,
    required this.completedAt,
    required this.durationMins,
    required this.notes,
    required this.setLogs,
  });

  final String userId;
  final String sessionType;
  final DateTime sessionDate;
  final DateTime? startedAt;
  final DateTime completedAt;
  final int? durationMins;
  final String notes;
  final List<WorkoutSetLogInput> setLogs;
}

class WorkoutDao {
  WorkoutDao();

  final Uuid _uuid = const Uuid();

  Future<List<ExerciseProgramRow>> getExerciseProgramForSession(
    String sessionType,
  ) async {
    // This DAO is intentionally decoupled from a generated Drift database to keep
    // it portable while backend/database agents evolve in parallel.
    return _seedProgram.where((row) => row.sessionType == sessionType).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  Future<String> insertWorkoutSessionAndExerciseLogs(
    WorkoutSessionWriteInput input,
  ) async {
    final sessionId = _uuid.v4();

    // Value() wrappers are preserved for future Drift companion inserts.
    final sessionPayload = <String, Object?>{
      'id': Value(sessionId).value,
      'user_id': Value(input.userId).value,
      'session_type': Value(input.sessionType).value,
      'session_date': Value(input.sessionDate.toIso8601String()).value,
      'started_at': Value(input.startedAt?.toIso8601String()).value,
      'completed_at': Value(input.completedAt.toIso8601String()).value,
      'duration_mins': Value(input.durationMins).value,
      'notes': Value(input.notes).value,
    };

    final exercisePayload = input.setLogs
        .map(
          (setLog) => <String, Object?>{
            'id': Value(_uuid.v4()).value,
            'session_id': Value(sessionId).value,
            'user_id': Value(input.userId).value,
            'exercise_name': Value(setLog.exerciseName).value,
            'set_number': Value(setLog.setNumber).value,
            'reps': Value(setLog.reps).value,
            'weight_kg': Value(setLog.weightKg).value,
            'rpe': Value(setLog.rpe).value,
          },
        )
        .toList(growable: false);

    if (sessionPayload.isEmpty || exercisePayload.isEmpty) {
      throw StateError('Workout payload must not be empty.');
    }

    return sessionId;
  }
}

const List<ExerciseProgramRow> _seedProgram = <ExerciseProgramRow>[
  ExerciseProgramRow(
    id: '1',
    sessionType: 'upper_a',
    exerciseName: 'Incline Dumbbell Press',
    targetSets: 4,
    targetReps: '8-10',
    restSeconds: 120,
    sortOrder: 1,
  ),
  ExerciseProgramRow(
    id: '2',
    sessionType: 'upper_a',
    exerciseName: 'Flat Dumbbell Press',
    targetSets: 3,
    targetReps: '10-12',
    restSeconds: 90,
    sortOrder: 2,
  ),
  ExerciseProgramRow(
    id: '3',
    sessionType: 'upper_b',
    exerciseName: 'Barbell Deadlift',
    targetSets: 4,
    targetReps: '5-6',
    restSeconds: 150,
    sortOrder: 1,
  ),
  ExerciseProgramRow(
    id: '4',
    sessionType: 'upper_b',
    exerciseName: 'Chest Supported Row',
    targetSets: 4,
    targetReps: '8-10',
    restSeconds: 90,
    sortOrder: 2,
  ),
  ExerciseProgramRow(
    id: '5',
    sessionType: 'upper_c',
    exerciseName: 'Seated Dumbbell Shoulder Press',
    targetSets: 4,
    targetReps: '8-10',
    restSeconds: 120,
    sortOrder: 1,
  ),
  ExerciseProgramRow(
    id: '6',
    sessionType: 'upper_c',
    exerciseName: 'Cable Lateral Raise',
    targetSets: 4,
    targetReps: '12-15',
    restSeconds: 75,
    sortOrder: 2,
  ),
  ExerciseProgramRow(
    id: '7',
    sessionType: 'lower_a',
    exerciseName: 'High Bar Back Squat',
    targetSets: 4,
    targetReps: '6-8',
    restSeconds: 150,
    sortOrder: 1,
  ),
  ExerciseProgramRow(
    id: '8',
    sessionType: 'lower_b',
    exerciseName: 'Romanian Deadlift',
    targetSets: 4,
    targetReps: '8-10',
    restSeconds: 120,
    sortOrder: 1,
  ),
  ExerciseProgramRow(
    id: '9',
    sessionType: 'lower_c',
    exerciseName: 'Hip Thrust',
    targetSets: 4,
    targetReps: '8-12',
    restSeconds: 120,
    sortOrder: 1,
  ),
];
