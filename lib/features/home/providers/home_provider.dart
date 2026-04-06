// lib/features/home/providers/home_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:grindos/data/local/app_database.dart';
import 'package:grindos/data/local/database_provider.dart';
import 'package:grindos/features/onboarding/services/onboarding_profile_service.dart';

class HomeState {
  const HomeState({
    this.isLoading = true,
    this.userId = 'current-user',
    this.displayName = '',
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.freezeCount = 3,
    this.level = 1,
    this.currentXp = 0,
    this.xpForNextLevel = 100,
    this.workoutComplete = false,
    this.walkDone = false,
    this.dietLogged = false,
    this.moodLogged = false,
    this.moodScore,
    this.energyScore,
    this.readingDone = false,
    this.hasCompletedFirstWorkout = false,
    this.primaryGoalLabel,
    this.experienceLevelLabel,
    this.todaySessionType = 'upper_a',
    this.todaySessionName = 'UPPER A — PUSH',
  });

  final bool isLoading;
  final String userId;
  final String displayName;
  final int currentStreak;
  final int longestStreak;
  final int freezeCount;
  final int level;
  final int currentXp;
  final int xpForNextLevel;
  final bool workoutComplete;
  final bool walkDone;
  final bool dietLogged;
  final bool moodLogged;
  final int? moodScore;
  final int? energyScore;
  final bool readingDone;
  final bool hasCompletedFirstWorkout;
  final String? primaryGoalLabel;
  final String? experienceLevelLabel;
  final String todaySessionType;
  final String todaySessionName;

  int get completedTaskCount {
    int count = 0;
    if (workoutComplete) count++;
    if (walkDone) count++;
    if (dietLogged) count++;
    if (moodLogged) count++;
    if (readingDone) count++;
    return count;
  }

  int get xpEarnedToday {
    int xp = 0;
    if (workoutComplete) xp += 25;
    if (walkDone) xp += 10;
    if (dietLogged) xp += 10;
    if (moodLogged) xp += 5;
    if (readingDone) xp += 10;
    return xp;
  }

  HomeState copyWith({
    bool? isLoading,
    String? userId,
    String? displayName,
    int? currentStreak,
    int? longestStreak,
    int? freezeCount,
    int? level,
    int? currentXp,
    int? xpForNextLevel,
    bool? workoutComplete,
    bool? walkDone,
    bool? dietLogged,
    bool? moodLogged,
    int? moodScore,
    int? energyScore,
    bool? readingDone,
    bool? hasCompletedFirstWorkout,
    String? primaryGoalLabel,
    String? experienceLevelLabel,
    String? todaySessionType,
    String? todaySessionName,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      freezeCount: freezeCount ?? this.freezeCount,
      level: level ?? this.level,
      currentXp: currentXp ?? this.currentXp,
      xpForNextLevel: xpForNextLevel ?? this.xpForNextLevel,
      workoutComplete: workoutComplete ?? this.workoutComplete,
      walkDone: walkDone ?? this.walkDone,
      dietLogged: dietLogged ?? this.dietLogged,
      moodLogged: moodLogged ?? this.moodLogged,
      moodScore: moodScore ?? this.moodScore,
      energyScore: energyScore ?? this.energyScore,
      readingDone: readingDone ?? this.readingDone,
      hasCompletedFirstWorkout:
          hasCompletedFirstWorkout ?? this.hasCompletedFirstWorkout,
      primaryGoalLabel: primaryGoalLabel ?? this.primaryGoalLabel,
      experienceLevelLabel: experienceLevelLabel ?? this.experienceLevelLabel,
      todaySessionType: todaySessionType ?? this.todaySessionType,
      todaySessionName: todaySessionName ?? this.todaySessionName,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier(this._db, this._userId) : super(const HomeState()) {
    _init();
  }

  final AppDatabase _db;
  final String _userId;
  static const _uuid = Uuid();
  final OnboardingProfileService _onboardingProfileService =
      OnboardingProfileService();

  Future<void> _init() async {
    final weekday = DateTime.now().weekday;
    final (sessionType, sessionName) = _getSessionForDay(weekday);
    final onboardingProfile = await _onboardingProfileService.getProfile();

    // Ensure user exists
    var user = await _db.getUserById(_userId);
    if (user == null) {
      await _db.upsertUser(UsersCompanion.insert(
        id: _userId,
        displayName: const Value(''),
      ));
      user = await _db.getUserById(_userId);
    }

    // Ensure streak state exists
    var streakState = await _db.getStreakState(_userId);
    if (streakState == null) {
      await _db.upsertStreakState(StreakStateCompanion.insert(
        userId: _userId,
      ));
      streakState = await _db.getStreakState(_userId);
    }

    // Get or create today's daily log
    final today = DateTime.now();
    var dailyLog = await _db.getDailyLog(_userId, today);
    if (dailyLog == null) {
      final logId = _uuid.v4();
      await _db.upsertDailyLog(DailyLogsCompanion.insert(
        id: logId,
        userId: _userId,
        logDate: DateTime(today.year, today.month, today.day),
      ));
      dailyLog = await _db.getDailyLog(_userId, today);
    }

    final completedWorkout = await (_db.select(_db.dailyLogs)
          ..where(
              (t) => t.userId.equals(_userId) & t.workoutComplete.equals(true))
          ..limit(1))
        .getSingleOrNull();

    final profileDisplayName = onboardingProfile.displayName.trim();
    final persistedDisplayName = user?.displayName?.trim() ?? '';
    final displayName = persistedDisplayName.isNotEmpty
        ? persistedDisplayName
        : profileDisplayName;

    // Calculate XP for next level (exponential scaling)
    final level = user?.level ?? 1;
    final xpForNext = _calculateXpForLevel(level);

    state = state.copyWith(
      isLoading: false,
      displayName: displayName,
      currentStreak: streakState?.currentStreak ?? 0,
      longestStreak: streakState?.longestStreak ?? 0,
      freezeCount: user?.freezeCredits ?? 3,
      level: level,
      currentXp: (user?.xpTotal ?? 0) % xpForNext,
      xpForNextLevel: xpForNext,
      workoutComplete: dailyLog?.workoutComplete ?? false,
      walkDone: dailyLog?.walkDone ?? false,
      dietLogged: dailyLog?.dietLogged ?? false,
      moodLogged: dailyLog?.moodScore != null,
      moodScore: dailyLog?.moodScore,
      energyScore: dailyLog?.energyScore,
      readingDone: dailyLog?.readingDone ?? false,
      hasCompletedFirstWorkout: completedWorkout != null,
      primaryGoalLabel: onboardingProfile.primaryGoal?.label,
      experienceLevelLabel: onboardingProfile.experienceLevel?.label,
      todaySessionType: sessionType,
      todaySessionName: sessionName,
    );
  }

  int _calculateXpForLevel(int level) {
    // XP required doubles every level, starting at 100
    return (100 * (1.5 * level)).round();
  }

  static (String, String) _getSessionForDay(int weekday) {
    switch (weekday) {
      case 1:
        return ('upper_a', 'UPPER A — PUSH');
      case 2:
        return ('lower_a', 'LOWER A — QUADS');
      case 3:
        return ('upper_b', 'UPPER B — PULL');
      case 4:
        return ('lower_b', 'LOWER B — POSTERIOR');
      case 5:
        return ('upper_c', 'UPPER C — SHOULDERS');
      case 6:
        return ('lower_c', 'LOWER C — GLUTES');
      case 7:
        return ('rest', 'REST DAY');
      default:
        return ('upper_a', 'UPPER A — PUSH');
    }
  }

  Future<void> completeWorkout() async {
    if (state.workoutComplete) return;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    // Update daily log
    final dailyLog = await _db.getDailyLog(_userId, today);
    if (dailyLog != null) {
      await _db.upsertDailyLog(DailyLogsCompanion(
        id: Value(dailyLog.id),
        userId: Value(_userId),
        logDate: Value(todayDate),
        workoutComplete: const Value(true),
        walkDone: Value(dailyLog.walkDone),
        dietLogged: Value(dailyLog.dietLogged),
        moodScore: Value(dailyLog.moodScore),
        energyScore: Value(dailyLog.energyScore),
        readingDone: Value(dailyLog.readingDone),
        xpEarned: Value(dailyLog.xpEarned + 25),
        updatedAt: Value(DateTime.now()),
      ));
    }

    // Update streak
    final streakState = await _db.getStreakState(_userId);
    final newStreak = (streakState?.currentStreak ?? 0) + 1;
    final longestStreak = newStreak > (streakState?.longestStreak ?? 0)
        ? newStreak
        : (streakState?.longestStreak ?? 0);

    await _db.upsertStreakState(StreakStateCompanion(
      userId: Value(_userId),
      currentStreak: Value(newStreak),
      longestStreak: Value(longestStreak),
      lastLogDate: Value(todayDate),
      updatedAt: Value(DateTime.now()),
    ));

    // Update XP
    await _addXp(25);

    state = state.copyWith(
      workoutComplete: true,
      hasCompletedFirstWorkout: true,
      currentStreak: newStreak,
      longestStreak: longestStreak,
    );
  }

  Future<void> toggleWalk() async {
    final newValue = !state.walkDone;
    await _updateDailyTask(walkDone: newValue);
    await _addXp(newValue ? 10 : -10);
    state = state.copyWith(walkDone: newValue);
  }

  Future<void> toggleDiet() async {
    final newValue = !state.dietLogged;
    await _updateDailyTask(dietLogged: newValue);
    await _addXp(newValue ? 10 : -10);
    state = state.copyWith(dietLogged: newValue);
  }

  Future<void> setMood(int mood, {int? energy}) async {
    final wasLogged = state.moodLogged;
    await _updateDailyTask(moodScore: mood, energyScore: energy);
    if (!wasLogged) await _addXp(5);
    state = state.copyWith(
      moodLogged: true,
      moodScore: mood,
      energyScore: energy,
    );
  }

  Future<void> toggleReading() async {
    final newValue = !state.readingDone;
    await _updateDailyTask(readingDone: newValue);
    await _addXp(newValue ? 10 : -10);
    state = state.copyWith(readingDone: newValue);
  }

  Future<void> _updateDailyTask({
    bool? walkDone,
    bool? dietLogged,
    int? moodScore,
    int? energyScore,
    bool? readingDone,
  }) async {
    final today = DateTime.now();
    final dailyLog = await _db.getDailyLog(_userId, today);
    if (dailyLog == null) return;

    await _db.upsertDailyLog(DailyLogsCompanion(
      id: Value(dailyLog.id),
      userId: Value(_userId),
      logDate: Value(DateTime(today.year, today.month, today.day)),
      workoutComplete: Value(dailyLog.workoutComplete),
      walkDone: Value(walkDone ?? dailyLog.walkDone),
      dietLogged: Value(dietLogged ?? dailyLog.dietLogged),
      moodScore: Value(moodScore ?? dailyLog.moodScore),
      energyScore: Value(energyScore ?? dailyLog.energyScore),
      readingDone: Value(readingDone ?? dailyLog.readingDone),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<void> _addXp(int amount) async {
    final user = await _db.getUserById(_userId);
    if (user == null) return;

    var newXpTotal = (user.xpTotal) + amount;
    if (newXpTotal < 0) newXpTotal = 0;

    var newLevel = user.level;
    var xpForNext = _calculateXpForLevel(newLevel);

    // Check for level up
    while (newXpTotal >= xpForNext * newLevel) {
      newLevel++;
      xpForNext = _calculateXpForLevel(newLevel);
    }

    await _db.upsertUser(UsersCompanion(
      id: Value(_userId),
      displayName: Value(user.displayName),
      xpTotal: Value(newXpTotal),
      level: Value(newLevel),
      freezeCredits: Value(user.freezeCredits),
      updatedAt: Value(DateTime.now()),
    ));

    final currentXp = newXpTotal % xpForNext;
    state = state.copyWith(
      currentXp: currentXp,
      xpForNextLevel: xpForNext,
      level: newLevel,
    );
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    await _init();
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final db = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  return HomeNotifier(db, userId);
});
