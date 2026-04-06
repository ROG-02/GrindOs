// lib/domain/models/user_stats.dart

class UserStats {
  const UserStats({
    required this.userId,
    required this.currentStreak,
    required this.longestStreak,
    required this.freezeCount,
    required this.level,
    required this.totalXp,
    required this.currentLevelXp,
    required this.xpForNextLevel,
    required this.totalWorkouts,
    required this.totalExercises,
    required this.memberSince,
  });

  final String userId;
  final int currentStreak;
  final int longestStreak;
  final int freezeCount;
  final int level;
  final int totalXp;
  final int currentLevelXp;
  final int xpForNextLevel;
  final int totalWorkouts;
  final int totalExercises;
  final DateTime memberSince;

  double get levelProgress => currentLevelXp / xpForNextLevel;

  factory UserStats.empty(String userId) {
    return UserStats(
      userId: userId,
      currentStreak: 0,
      longestStreak: 0,
      freezeCount: 3,
      level: 1,
      totalXp: 0,
      currentLevelXp: 0,
      xpForNextLevel: 100,
      totalWorkouts: 0,
      totalExercises: 0,
      memberSince: DateTime.now(),
    );
  }

  UserStats copyWith({
    String? userId,
    int? currentStreak,
    int? longestStreak,
    int? freezeCount,
    int? level,
    int? totalXp,
    int? currentLevelXp,
    int? xpForNextLevel,
    int? totalWorkouts,
    int? totalExercises,
    DateTime? memberSince,
  }) {
    return UserStats(
      userId: userId ?? this.userId,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      freezeCount: freezeCount ?? this.freezeCount,
      level: level ?? this.level,
      totalXp: totalXp ?? this.totalXp,
      currentLevelXp: currentLevelXp ?? this.currentLevelXp,
      xpForNextLevel: xpForNextLevel ?? this.xpForNextLevel,
      totalWorkouts: totalWorkouts ?? this.totalWorkouts,
      totalExercises: totalExercises ?? this.totalExercises,
      memberSince: memberSince ?? this.memberSince,
    );
  }
}

/// XP rewards for different actions
class XpRewards {
  XpRewards._();

  static const int workoutComplete = 25;
  static const int setComplete = 2;
  static const int exerciseComplete = 5;
  static const int walkTask = 10;
  static const int dietTask = 10;
  static const int moodTask = 5;
  static const int readingTask = 10;
  static const int dailyQuestBonus = 50;
  static const int streakMilestone7 = 100;
  static const int streakMilestone15 = 200;
  static const int streakMilestone30 = 500;
  static const int streakMilestone60 = 1000;
}

/// Calculate level from total XP
class LevelCalculator {
  LevelCalculator._();

  /// XP required for each level (exponential growth)
  static int xpForLevel(int level) {
    return (100 * (1.2 * (level - 1) + 1)).round();
  }

  /// Calculate level from total XP
  static (int level, int currentLevelXp, int xpForNext) fromTotalXp(int totalXp) {
    int level = 1;
    int remainingXp = totalXp;
    int xpNeeded = xpForLevel(level);

    while (remainingXp >= xpNeeded) {
      remainingXp -= xpNeeded;
      level++;
      xpNeeded = xpForLevel(level);
    }

    return (level, remainingXp, xpNeeded);
  }
}
