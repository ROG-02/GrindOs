// lib/data/repositories/workout_repository.dart
import 'package:drift/drift.dart';
import 'package:grindos/data/local/app_database.dart';
import 'package:uuid/uuid.dart';

class WorkoutSetEntryInput {
  const WorkoutSetEntryInput({
    required this.exerciseName,
    required this.setNumber,
    required this.reps,
    required this.weightKg,
    this.rpe,
    required this.isDone,
  });

  final String exerciseName;
  final int setNumber;
  final int? reps;
  final double? weightKg;
  final int? rpe;
  final bool isDone;
}

class WorkoutCompletionInput {
  const WorkoutCompletionInput({
    required this.userId,
    required this.sessionType,
    required this.sessionDate,
    required this.startedAt,
    required this.completedAt,
    required this.notes,
    required this.sets,
  });

  final String userId;
  final String sessionType;
  final DateTime sessionDate;
  final DateTime? startedAt;
  final DateTime completedAt;
  final String notes;
  final List<WorkoutSetEntryInput> sets;
}

class ExerciseDefinition {
  const ExerciseDefinition({
    required this.exerciseName,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
  });

  final String exerciseName;
  final int targetSets;
  final String targetReps;
  final int? restSeconds;
}

abstract class WorkoutRepository {
  Future<List<ExerciseDefinition>> getExerciseProgram(String sessionType);

  Future<void> completeWorkoutSession(WorkoutCompletionInput input);
}

class WorkoutRepositoryImpl implements WorkoutRepository {
  WorkoutRepositoryImpl(this._db);

  final AppDatabase _db;
  final _uuid = const Uuid();

  @override
  Future<List<ExerciseDefinition>> getExerciseProgram(
    String sessionType,
  ) async {
    final rows = await _db.getExerciseProgram(sessionType);
    return rows
        .map(
          (row) => ExerciseDefinition(
            exerciseName: row.exerciseName,
            targetSets: row.targetSets,
            targetReps: row.targetReps,
            restSeconds: row.restSeconds,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<void> completeWorkoutSession(WorkoutCompletionInput input) async {
    final completedSets = input.sets
        .where((set) => set.isDone)
        .toList(growable: false);
    final durationMinutes = input.startedAt == null
        ? null
        : input.completedAt.difference(input.startedAt!).inMinutes;

    final sessionId = _uuid.v4();

    // Insert workout session
    await _db.insertWorkoutSession(
      WorkoutSessionsCompanion.insert(
        id: sessionId,
        userId: input.userId,
        sessionType: input.sessionType,
        sessionDate: input.sessionDate,
        startedAt: Value(input.startedAt),
        completedAt: Value(input.completedAt),
        durationMins: Value(durationMinutes),
        notes: Value(input.notes),
      ),
    );

    // Insert exercise logs
    final logs = completedSets.map((set) {
      return ExerciseLogsCompanion.insert(
        id: _uuid.v4(),
        sessionId: sessionId,
        userId: input.userId,
        exerciseName: set.exerciseName,
        setNumber: set.setNumber,
        reps: Value(set.reps),
        weightKg: Value(set.weightKg),
        rpe: Value(set.rpe),
      );
    }).toList();

    if (logs.isNotEmpty) {
      await _db.insertExerciseLogs(logs);
    }

    // Update daily log to mark workout complete
    final today = DateTime.now();
    final dateOnly = DateTime(today.year, today.month, today.day);
    final existing = await _db.getDailyLog(input.userId, dateOnly);

    if (existing != null) {
      // IMPORTANT: Preserve all existing fields to prevent data loss
      await _db.upsertDailyLog(
        DailyLogsCompanion(
          id: Value(existing.id),
          userId: Value(input.userId),
          logDate: Value(existing.logDate),
          workoutComplete: const Value(true),
          walkDone: Value(existing.walkDone),
          dietLogged: Value(existing.dietLogged),
          moodScore: Value(existing.moodScore),
          energyScore: Value(existing.energyScore),
          readingDone: Value(existing.readingDone),
          xpEarned: Value(existing.xpEarned + 25),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await _db.upsertDailyLog(
        DailyLogsCompanion.insert(
          id: _uuid.v4(),
          userId: input.userId,
          logDate: dateOnly,
          workoutComplete: const Value(true),
          xpEarned: const Value(25),
        ),
      );
    }
  }
}
