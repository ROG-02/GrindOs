class StreakStateSnapshot {
  const StreakStateSnapshot({
    required this.currentStreak,
    required this.longestStreak,
    required this.lastLogDate,
    required this.lastCheckedDate,
    required this.freezeUsedToday,
    required this.freezeCount,
  });

  final int currentStreak;
  final int longestStreak;
  final DateTime? lastLogDate;
  final DateTime? lastCheckedDate;
  final bool freezeUsedToday;
  final int freezeCount;

  StreakStateSnapshot copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastLogDate,
    bool clearLastLogDate = false,
    DateTime? lastCheckedDate,
    bool clearLastCheckedDate = false,
    bool? freezeUsedToday,
    int? freezeCount,
  }) {
    return StreakStateSnapshot(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastLogDate: clearLastLogDate ? null : (lastLogDate ?? this.lastLogDate),
      lastCheckedDate: clearLastCheckedDate
          ? null
          : (lastCheckedDate ?? this.lastCheckedDate),
      freezeUsedToday: freezeUsedToday ?? this.freezeUsedToday,
      freezeCount: freezeCount ?? this.freezeCount,
    );
  }
}

class DailyLogSnapshot {
  const DailyLogSnapshot({
    required this.logDate,
    required this.workoutComplete,
    required this.freezeUsed,
    this.walkDone = false,
    this.dietLogged = false,
    this.moodLogged = false,
    this.readingDone = false,
  }) : assert(
          !(workoutComplete && freezeUsed),
          'workoutComplete and freezeUsed cannot both be true for the same date.',
        );

  final DateTime logDate;
  final bool workoutComplete;
  final bool freezeUsed;

  // Optional tasks intentionally do not influence streak math.
  final bool walkDone;
  final bool dietLogged;
  final bool moodLogged;
  final bool readingDone;
}

class DailyLogUpsert {
  const DailyLogUpsert({
    required this.logDate,
    required this.workoutComplete,
    required this.freezeUsed,
  }) : assert(
          !(workoutComplete && freezeUsed),
          'workoutComplete and freezeUsed cannot both be true for the same date.',
        );

  final DateTime logDate;
  final bool workoutComplete;
  final bool freezeUsed;
}

class AppOpenResult {
  const AppOpenResult({
    required this.updatedState,
    required this.freezeConsumedForYesterday,
    required this.streakReset,
    required this.yesterdayLogUpsert,
  });

  final StreakStateSnapshot updatedState;
  final bool freezeConsumedForYesterday;
  final bool streakReset;
  final DailyLogUpsert? yesterdayLogUpsert;
}

class WorkoutCompletionResult {
  const WorkoutCompletionResult({
    required this.updatedState,
    required this.returnedFreeze,
    required this.awardedMilestoneType,
    required this.freezeBonusAwarded,
    required this.todayLogUpsert,
  });

  final StreakStateSnapshot updatedState;
  final bool returnedFreeze;
  final String? awardedMilestoneType;
  final int freezeBonusAwarded;
  final DailyLogUpsert? todayLogUpsert;
}

class StreakService {
  static const int defaultFreezeCount = 3;
  static const int maxFreezeCount = 7;

  static const Set<int> _freezeMilestoneDays = {15, 20, 40, 60};

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSunday(DateTime date) =>
      dateOnly(date).weekday == DateTime.sunday;

  static String milestoneTypeForStreak(int streakDay) => 'streak_$streakDay';

  AppOpenResult checkOnAppOpen({
    required DateTime today,
    required StreakStateSnapshot streakState,
    required DailyLogSnapshot? yesterdayLog,
  }) {
    final todayDate = dateOnly(today);
    final alreadyCheckedToday =
        _isSameDate(streakState.lastCheckedDate, todayDate);

    if (alreadyCheckedToday) {
      return AppOpenResult(
        updatedState: streakState.copyWith(
          freezeCount: _clampFreeze(streakState.freezeCount),
        ),
        freezeConsumedForYesterday: false,
        streakReset: false,
        yesterdayLogUpsert: null,
      );
    }

    final yesterday = todayDate.subtract(const Duration(days: 1));
    final workoutLoggedYesterday = yesterdayLog?.workoutComplete ?? false;
    final freezeAlreadyUsedYesterday = yesterdayLog?.freezeUsed ?? false;

    // New check window starts. Clear the flag unless we consume a freeze below.
    var nextState = streakState.copyWith(
      freezeUsedToday: false,
      freezeCount: _clampFreeze(streakState.freezeCount),
      lastCheckedDate: todayDate,
    );

    if (isSunday(yesterday) ||
        workoutLoggedYesterday ||
        freezeAlreadyUsedYesterday) {
      return AppOpenResult(
        updatedState: nextState,
        freezeConsumedForYesterday: false,
        streakReset: false,
        yesterdayLogUpsert: null,
      );
    }

    if (nextState.freezeCount == 0) {
      return AppOpenResult(
        updatedState: nextState.copyWith(currentStreak: 0),
        freezeConsumedForYesterday: false,
        streakReset: true,
        yesterdayLogUpsert: null,
      );
    }

    nextState = nextState.copyWith(
      freezeCount: nextState.freezeCount - 1,
      freezeUsedToday: true,
    );

    return AppOpenResult(
      updatedState: nextState,
      freezeConsumedForYesterday: true,
      streakReset: false,
      yesterdayLogUpsert: DailyLogUpsert(
        logDate: yesterday,
        workoutComplete: false,
        freezeUsed: true,
      ),
    );
  }

  WorkoutCompletionResult completeGymWorkout({
    required DateTime today,
    required StreakStateSnapshot streakState,
    required DailyLogSnapshot? todayLog,
    required Set<String> existingMilestoneTypes,
  }) {
    final todayDate = dateOnly(today);

    if (todayLog?.workoutComplete ?? false) {
      return WorkoutCompletionResult(
        updatedState: streakState.copyWith(
          freezeCount: _clampFreeze(streakState.freezeCount),
        ),
        returnedFreeze: false,
        awardedMilestoneType: null,
        freezeBonusAwarded: 0,
        todayLogUpsert: null,
      );
    }

    var freezeCount = _clampFreeze(streakState.freezeCount);
    var returnedFreeze = false;

    if (streakState.freezeUsedToday) {
      freezeCount = _clampFreeze(freezeCount + 1);
      returnedFreeze = true;
    }

    final newStreak = streakState.currentStreak + 1;
    final newLongest = newStreak > streakState.longestStreak
        ? newStreak
        : streakState.longestStreak;

    String? milestoneToInsert;
    var bonusAwarded = 0;

    if (_freezeMilestoneDays.contains(newStreak)) {
      final milestoneType = milestoneTypeForStreak(newStreak);
      if (!existingMilestoneTypes.contains(milestoneType)) {
        milestoneToInsert = milestoneType;
        final beforeBonus = freezeCount;
        freezeCount = _clampFreeze(freezeCount + 2);
        bonusAwarded = freezeCount - beforeBonus;
      }
    }

    final updatedState = streakState.copyWith(
      currentStreak: newStreak,
      longestStreak: newLongest,
      lastLogDate: todayDate,
      freezeUsedToday: false,
      freezeCount: freezeCount,
    );

    return WorkoutCompletionResult(
      updatedState: updatedState,
      returnedFreeze: returnedFreeze,
      awardedMilestoneType: milestoneToInsert,
      freezeBonusAwarded: bonusAwarded,
      todayLogUpsert: DailyLogUpsert(
        logDate: todayDate,
        workoutComplete: true,
        freezeUsed: false,
      ),
    );
  }

  bool _isSameDate(DateTime? first, DateTime second) {
    if (first == null) return false;
    final a = dateOnly(first);
    final b = dateOnly(second);
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int _clampFreeze(int value) => value.clamp(0, maxFreezeCount).toInt();
}
