// lib/domain/services/streak_service.dart
// Pure Dart - NO Flutter imports allowed

/// Result of a streak check operation.
class StreakCheckResult {
  const StreakCheckResult({
    required this.newStreak,
    required this.longestStreak,
    required this.freezeCount,
    required this.freezeUsedToday,
    required this.streakBroken,
    required this.milestoneReached,
  });

  final int newStreak;
  final int longestStreak;
  final int freezeCount;
  final bool freezeUsedToday;
  final bool streakBroken;
  final int? milestoneReached;

  StreakCheckResult copyWith({
    int? newStreak,
    int? longestStreak,
    int? freezeCount,
    bool? freezeUsedToday,
    bool? streakBroken,
    int? milestoneReached,
  }) {
    return StreakCheckResult(
      newStreak: newStreak ?? this.newStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      freezeCount: freezeCount ?? this.freezeCount,
      freezeUsedToday: freezeUsedToday ?? this.freezeUsedToday,
      streakBroken: streakBroken ?? this.streakBroken,
      milestoneReached: milestoneReached ?? this.milestoneReached,
    );
  }
}

/// Input data for streak check.
class StreakInput {
  const StreakInput({
    required this.currentStreak,
    required this.longestStreak,
    required this.freezeCount,
    required this.lastGymDate,
    required this.todayDate,
    required this.gymCompletedToday,
    required this.existingMilestones,
  });

  final int currentStreak;
  final int longestStreak;
  final int freezeCount;
  final DateTime? lastGymDate;
  final DateTime todayDate;
  final bool gymCompletedToday;
  final Set<int> existingMilestones;
}

/// Pure Dart streak service with all business logic.
/// 
/// Rules from master context:
/// - Only gym workout completion triggers streak increment
/// - Sunday is built-in rest day (never breaks streak, no freeze consumed)
/// - Freeze crystals: default 3, max 7, consumed on missed non-Sunday day
/// - Freeze returned if gym completed same day after being consumed
/// - Milestones: 7, 15, 20, 30, 40, 50, 60, 75 days
/// - Milestone bonus: +2 crystals at streaks 15, 20, 40, 60
class StreakService {
  /// Milestone day thresholds that award achievements.
  static const List<int> milestones = [7, 15, 20, 30, 40, 50, 60, 75];

  /// Milestones that award bonus freeze crystals (+2).
  static const List<int> freezeBonusMilestones = [15, 20, 40, 60];

  /// Default freeze crystals for new accounts.
  static const int defaultFreezeCount = 3;

  /// Maximum freeze crystals allowed.
  static const int maxFreezeCount = 7;

  /// Check if a date is Sunday.
  static bool isSunday(DateTime date) => date.weekday == DateTime.sunday;

  /// Get date-only (no time component) for comparison.
  static DateTime dateOnly(DateTime date) => 
      DateTime(date.year, date.month, date.day);

  /// Calculate the number of days between two dates (ignoring time).
  static int daysBetween(DateTime from, DateTime to) {
    final fromDate = dateOnly(from);
    final toDate = dateOnly(to);
    return toDate.difference(fromDate).inDays;
  }

  /// Check if yesterday was a Sunday relative to given date.
  static bool wasYesterdaySunday(DateTime today) {
    final yesterday = today.subtract(const Duration(days: 1));
    return isSunday(yesterday);
  }

  /// Process workout completion for today.
  /// 
  /// Call this when user marks gym as complete.
  /// Returns updated streak state.
  StreakCheckResult processWorkoutComplete({
    required int currentStreak,
    required int longestStreak,
    required int freezeCount,
    required DateTime? lastGymDate,
    required DateTime todayDate,
    required bool freezeWasUsedToday,
    required Set<int> existingMilestones,
  }) {
    final today = dateOnly(todayDate);
    final lastGym = lastGymDate != null ? dateOnly(lastGymDate) : null;

    // If already logged today, no change
    if (lastGym != null && lastGym == today) {
      return StreakCheckResult(
        newStreak: currentStreak,
        longestStreak: longestStreak,
        freezeCount: freezeCount,
        freezeUsedToday: freezeWasUsedToday,
        streakBroken: false,
        milestoneReached: null,
      );
    }

    // Increment streak
    final newStreak = currentStreak + 1;
    final newLongest = newStreak > longestStreak ? newStreak : longestStreak;

    // If freeze was used today but user completed gym, return the freeze
    var newFreezeCount = freezeCount;
    var freezeUsedToday = freezeWasUsedToday;
    if (freezeWasUsedToday) {
      newFreezeCount = (freezeCount + 1).clamp(0, maxFreezeCount);
      freezeUsedToday = false;
    }

    // Check for milestone
    int? milestoneReached;
    if (milestones.contains(newStreak) && !existingMilestones.contains(newStreak)) {
      milestoneReached = newStreak;
      
      // Award bonus freeze crystals for specific milestones
      if (freezeBonusMilestones.contains(newStreak)) {
        newFreezeCount = (newFreezeCount + 2).clamp(0, maxFreezeCount);
      }
    }

    return StreakCheckResult(
      newStreak: newStreak,
      longestStreak: newLongest,
      freezeCount: newFreezeCount,
      freezeUsedToday: freezeUsedToday,
      streakBroken: false,
      milestoneReached: milestoneReached,
    );
  }

  /// Check streak status on app open.
  /// 
  /// This is called once per calendar day on app start.
  /// Handles missed days, freeze consumption, and Sunday immunity.
  StreakCheckResult checkStreakOnAppOpen({
    required int currentStreak,
    required int longestStreak,
    required int freezeCount,
    required DateTime? lastGymDate,
    required DateTime todayDate,
    required bool gymCompletedToday,
    required Set<int> existingMilestones,
  }) {
    final today = dateOnly(todayDate);
    final lastGym = lastGymDate != null ? dateOnly(lastGymDate) : null;

    // If gym already completed today, nothing to check
    if (gymCompletedToday) {
      return StreakCheckResult(
        newStreak: currentStreak,
        longestStreak: longestStreak,
        freezeCount: freezeCount,
        freezeUsedToday: false,
        streakBroken: false,
        milestoneReached: null,
      );
    }

    // If no previous gym date, this is a new user - no penalty
    if (lastGym == null) {
      return StreakCheckResult(
        newStreak: currentStreak,
        longestStreak: longestStreak,
        freezeCount: freezeCount,
        freezeUsedToday: false,
        streakBroken: false,
        milestoneReached: null,
      );
    }

    // If last gym was today (shouldn't happen if gymCompletedToday is false, but guard)
    if (lastGym == today) {
      return StreakCheckResult(
        newStreak: currentStreak,
        longestStreak: longestStreak,
        freezeCount: freezeCount,
        freezeUsedToday: false,
        streakBroken: false,
        milestoneReached: null,
      );
    }

    final daysSinceLastGym = daysBetween(lastGym, today);

    // If last gym was yesterday, streak is still active
    if (daysSinceLastGym == 1) {
      return StreakCheckResult(
        newStreak: currentStreak,
        longestStreak: longestStreak,
        freezeCount: freezeCount,
        freezeUsedToday: false,
        streakBroken: false,
        milestoneReached: null,
      );
    }

    // Check for missed days (more than 1 day gap)
    // Need to check each missed day
    return _processMissedDays(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      freezeCount: freezeCount,
      lastGymDate: lastGym,
      todayDate: today,
      existingMilestones: existingMilestones,
    );
  }

  /// Process missed days between lastGymDate and today.
  StreakCheckResult _processMissedDays({
    required int currentStreak,
    required int longestStreak,
    required int freezeCount,
    required DateTime lastGymDate,
    required DateTime todayDate,
    required Set<int> existingMilestones,
  }) {
    var streak = currentStreak;
    var freezes = freezeCount;
    var freezeUsedToday = false;
    var streakBroken = false;

    // Iterate through each missed day (day after last gym up to yesterday)
    var checkDate = lastGymDate.add(const Duration(days: 1));
    final yesterday = todayDate.subtract(const Duration(days: 1));

    while (!checkDate.isAfter(yesterday)) {
      if (isSunday(checkDate)) {
        // Sunday - no penalty, streak continues
        checkDate = checkDate.add(const Duration(days: 1));
        continue;
      }

      // Non-Sunday missed day
      if (freezes > 0) {
        // Use a freeze crystal
        freezes--;
        if (checkDate == yesterday) {
          freezeUsedToday = true;
        }
      } else {
        // No freeze available - streak breaks
        streak = 0;
        streakBroken = true;
        break;
      }

      checkDate = checkDate.add(const Duration(days: 1));
    }

    // If today is not Sunday and we haven't broken yet, 
    // the user still has until end of today to complete
    // So we don't break the streak yet for today

    return StreakCheckResult(
      newStreak: streak,
      longestStreak: longestStreak,
      freezeCount: freezes,
      freezeUsedToday: freezeUsedToday,
      streakBroken: streakBroken,
      milestoneReached: null,
    );
  }

  /// Get the session type for a given weekday.
  /// 
  /// Returns the session type string based on PPL split:
  /// Monday → upper_a, Tuesday → lower_a, Wednesday → upper_b,
  /// Thursday → lower_b, Friday → upper_c, Saturday → lower_c,
  /// Sunday → null (rest day)
  static String? sessionTypeForWeekday(int weekday) {
    switch (weekday) {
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
        return null; // Rest day
      default:
        return null;
    }
  }

  /// Get display name for session type.
  static String sessionDisplayName(String sessionType) {
    switch (sessionType) {
      case 'upper_a':
        return 'UPPER A — PUSH';
      case 'upper_b':
        return 'UPPER B — PULL';
      case 'upper_c':
        return 'UPPER C — SHOULDERS';
      case 'lower_a':
        return 'LOWER A — QUADS';
      case 'lower_b':
        return 'LOWER B — POSTERIOR';
      case 'lower_c':
        return 'LOWER C — GLUTES';
      default:
        return sessionType.toUpperCase();
    }
  }

  /// Calculate XP required for a given level.
  /// Uses exponential scaling: 100 * (1.5 ^ (level - 1))
  static int xpRequiredForLevel(int level) {
    if (level <= 1) return 100;
    return (100 * _pow(1.5, level - 1)).round();
  }

  /// Simple power function for doubles.
  static double _pow(double base, int exponent) {
    if (exponent == 0) return 1.0;
    var result = 1.0;
    for (var i = 0; i < exponent; i++) {
      result *= base;
    }
    return result;
  }

  /// Add XP and handle level-up.
  /// Returns (newXp, newLevel, leveledUp).
  static ({int xp, int level, bool leveledUp}) addXp({
    required int currentXp,
    required int currentLevel,
    required int xpToAdd,
  }) {
    var xp = currentXp + xpToAdd;
    var level = currentLevel;
    var leveledUp = false;

    var xpForNext = xpRequiredForLevel(level);
    while (xp >= xpForNext) {
      xp -= xpForNext;
      level++;
      leveledUp = true;
      xpForNext = xpRequiredForLevel(level);
    }

    // Ensure XP doesn't go negative
    if (xp < 0) xp = 0;

    return (xp: xp, level: level, leveledUp: leveledUp);
  }
}
