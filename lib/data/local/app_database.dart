// lib/data/local/app_database.dart
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// === TABLES ===

class Users extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().nullable()();
  IntColumn get xpTotal => integer().withDefault(const Constant(0))();
  IntColumn get level => integer().withDefault(const Constant(1))();
  IntColumn get freezeCredits => integer().withDefault(const Constant(3))();
  TextColumn get analysisCache => text().nullable()();
  DateTimeColumn get lastAnalyzedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class StreakState extends Table {
  TextColumn get userId => text().references(Users, #id)();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastLogDate => dateTime().nullable()();
  BoolColumn get freezeUsedToday =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {userId};
}

class DailyLogs extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  DateTimeColumn get logDate => dateTime()();
  BoolColumn get workoutComplete =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get walkDone => boolean().withDefault(const Constant(false))();
  BoolColumn get dietLogged => boolean().withDefault(const Constant(false))();
  IntColumn get moodScore => integer().nullable()();
  IntColumn get energyScore => integer().nullable()();
  BoolColumn get readingDone => boolean().withDefault(const Constant(false))();
  IntColumn get xpEarned => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class WorkoutSessions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get sessionType => text()();
  DateTimeColumn get sessionDate => dateTime()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get durationMins => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class ExerciseLogs extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(WorkoutSessions, #id)();
  TextColumn get userId => text().references(Users, #id)();
  TextColumn get exerciseName => text()();
  IntColumn get setNumber => integer()();
  IntColumn get reps => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get rpe => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class ExercisePrograms extends Table {
  TextColumn get id => text()();
  TextColumn get sessionType => text()();
  TextColumn get exerciseName => text()();
  IntColumn get targetSets => integer()();
  TextColumn get targetReps => text()();
  IntColumn get restSeconds => integer().nullable()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class ProgressPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().references(Users, #id)();
  DateTimeColumn get photoDate => dateTime()();
  TextColumn get storagePath => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class PendingSyncs extends Table {
  TextColumn get id => text()();
  TextColumn get syncTableName => text().named('table_name')();
  TextColumn get recordId => text()();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

// === DATABASE ===

@DriftDatabase(tables: [
  Users,
  StreakState,
  DailyLogs,
  WorkoutSessions,
  ExerciseLogs,
  ExercisePrograms,
  ProgressPhotos,
  PendingSyncs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'grindos_db');
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _seedExerciseProgram();
      },
    );
  }

  Future<void> _seedExerciseProgram() async {
    final exercises = [
      // Upper A - Push
      ExerciseProgramsCompanion.insert(
        id: '1',
        sessionType: 'upper_a',
        exerciseName: 'Incline Dumbbell Press',
        targetSets: 4,
        targetReps: '8-10',
        restSeconds: const Value(120),
        sortOrder: 1,
      ),
      ExerciseProgramsCompanion.insert(
        id: '2',
        sessionType: 'upper_a',
        exerciseName: 'Flat Dumbbell Press',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(90),
        sortOrder: 2,
      ),
      ExerciseProgramsCompanion.insert(
        id: '3',
        sessionType: 'upper_a',
        exerciseName: 'Cable Fly',
        targetSets: 3,
        targetReps: '12-15',
        restSeconds: const Value(75),
        sortOrder: 3,
      ),
      ExerciseProgramsCompanion.insert(
        id: '4',
        sessionType: 'upper_a',
        exerciseName: 'Tricep Pushdown',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(60),
        sortOrder: 4,
      ),
      // Upper B - Pull
      ExerciseProgramsCompanion.insert(
        id: '5',
        sessionType: 'upper_b',
        exerciseName: 'Barbell Deadlift',
        targetSets: 4,
        targetReps: '5-6',
        restSeconds: const Value(150),
        sortOrder: 1,
      ),
      ExerciseProgramsCompanion.insert(
        id: '6',
        sessionType: 'upper_b',
        exerciseName: 'Chest Supported Row',
        targetSets: 4,
        targetReps: '8-10',
        restSeconds: const Value(90),
        sortOrder: 2,
      ),
      ExerciseProgramsCompanion.insert(
        id: '7',
        sessionType: 'upper_b',
        exerciseName: 'Lat Pulldown',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(75),
        sortOrder: 3,
      ),
      ExerciseProgramsCompanion.insert(
        id: '8',
        sessionType: 'upper_b',
        exerciseName: 'Bicep Curl',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(60),
        sortOrder: 4,
      ),
      // Upper C - Shoulders
      ExerciseProgramsCompanion.insert(
        id: '9',
        sessionType: 'upper_c',
        exerciseName: 'Seated Dumbbell Shoulder Press',
        targetSets: 4,
        targetReps: '8-10',
        restSeconds: const Value(120),
        sortOrder: 1,
      ),
      ExerciseProgramsCompanion.insert(
        id: '10',
        sessionType: 'upper_c',
        exerciseName: 'Cable Lateral Raise',
        targetSets: 4,
        targetReps: '12-15',
        restSeconds: const Value(75),
        sortOrder: 2,
      ),
      ExerciseProgramsCompanion.insert(
        id: '11',
        sessionType: 'upper_c',
        exerciseName: 'Face Pulls',
        targetSets: 3,
        targetReps: '15-20',
        restSeconds: const Value(60),
        sortOrder: 3,
      ),
      // Lower A - Quads
      ExerciseProgramsCompanion.insert(
        id: '12',
        sessionType: 'lower_a',
        exerciseName: 'High Bar Back Squat',
        targetSets: 4,
        targetReps: '6-8',
        restSeconds: const Value(150),
        sortOrder: 1,
      ),
      ExerciseProgramsCompanion.insert(
        id: '13',
        sessionType: 'lower_a',
        exerciseName: 'Leg Press',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(120),
        sortOrder: 2,
      ),
      ExerciseProgramsCompanion.insert(
        id: '14',
        sessionType: 'lower_a',
        exerciseName: 'Leg Extension',
        targetSets: 3,
        targetReps: '12-15',
        restSeconds: const Value(75),
        sortOrder: 3,
      ),
      ExerciseProgramsCompanion.insert(
        id: '15',
        sessionType: 'lower_a',
        exerciseName: 'Calf Raises',
        targetSets: 4,
        targetReps: '15-20',
        restSeconds: const Value(60),
        sortOrder: 4,
      ),
      // Lower B - Posterior
      ExerciseProgramsCompanion.insert(
        id: '16',
        sessionType: 'lower_b',
        exerciseName: 'Romanian Deadlift',
        targetSets: 4,
        targetReps: '8-10',
        restSeconds: const Value(120),
        sortOrder: 1,
      ),
      ExerciseProgramsCompanion.insert(
        id: '17',
        sessionType: 'lower_b',
        exerciseName: 'Lying Leg Curl',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(90),
        sortOrder: 2,
      ),
      ExerciseProgramsCompanion.insert(
        id: '18',
        sessionType: 'lower_b',
        exerciseName: 'Good Morning',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(90),
        sortOrder: 3,
      ),
      // Lower C - Glutes
      ExerciseProgramsCompanion.insert(
        id: '19',
        sessionType: 'lower_c',
        exerciseName: 'Hip Thrust',
        targetSets: 4,
        targetReps: '8-12',
        restSeconds: const Value(120),
        sortOrder: 1,
      ),
      ExerciseProgramsCompanion.insert(
        id: '20',
        sessionType: 'lower_c',
        exerciseName: 'Bulgarian Split Squat',
        targetSets: 3,
        targetReps: '10-12',
        restSeconds: const Value(90),
        sortOrder: 2,
      ),
      ExerciseProgramsCompanion.insert(
        id: '21',
        sessionType: 'lower_c',
        exerciseName: 'Cable Pull-Through',
        targetSets: 3,
        targetReps: '12-15',
        restSeconds: const Value(75),
        sortOrder: 3,
      ),
    ];

    await batch((batch) {
      batch.insertAll(exercisePrograms, exercises);
    });
  }
}

// === DAOs ===

extension AppDatabaseX on AppDatabase {
  // User operations
  Future<User?> getUserById(String id) =>
      (select(users)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsertUser(UsersCompanion user) =>
      into(users).insertOnConflictUpdate(user);

  // Streak operations
  Future<StreakStateData?> getStreakState(String userId) =>
      (select(streakState)..where((t) => t.userId.equals(userId)))
          .getSingleOrNull();

  Future<void> upsertStreakState(StreakStateCompanion state) =>
      into(streakState).insertOnConflictUpdate(state);

  // Daily log operations
  Future<DailyLog?> getDailyLog(String userId, DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    return (select(dailyLogs)
          ..where((t) =>
              t.userId.equals(userId) &
              t.logDate.isBetweenValues(
                dateOnly,
                dateOnly.add(const Duration(days: 1)),
              )))
        .getSingleOrNull();
  }

  Future<void> upsertDailyLog(DailyLogsCompanion log) =>
      into(dailyLogs).insertOnConflictUpdate(log);

  Stream<List<DailyLog>> watchDailyLogs(String userId, {int limit = 90}) =>
      (select(dailyLogs)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.logDate)])
            ..limit(limit))
          .watch();

  // Workout session operations
  Future<void> insertWorkoutSession(WorkoutSessionsCompanion session) =>
      into(workoutSessions).insert(session);

  Future<void> insertExerciseLogs(List<ExerciseLogsCompanion> logs) =>
      batch((batch) => batch.insertAll(exerciseLogs, logs));

  // Exercise program operations
  Future<List<ExerciseProgram>> getExerciseProgram(String sessionType) =>
      (select(exercisePrograms)
            ..where((t) => t.sessionType.equals(sessionType))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  // Pending sync operations
  Future<List<PendingSync>> getPendingSyncs() =>
      (select(pendingSyncs)..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  Future<void> insertPendingSync(PendingSyncsCompanion sync) =>
      into(pendingSyncs).insert(sync);

  Future<void> deletePendingSync(String id) =>
      (delete(pendingSyncs)..where((t) => t.id.equals(id))).go();

  // Progress photos
  Stream<List<ProgressPhoto>> watchProgressPhotos(String userId) =>
      (select(progressPhotos)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.photoDate)]))
          .watch();

  Future<void> insertProgressPhoto(ProgressPhotosCompanion photo) =>
      into(progressPhotos).insert(photo);
}
