// ignore_for_file: depend_on_referenced_packages

import 'package:flutter_test/flutter_test.dart';
import 'package:grindos/services/streak_service.dart';

void main() {
  late StreakService service;

  setUp(() {
    service = StreakService();
  });

  StreakStateSnapshot baseState({
    int currentStreak = 0,
    int longestStreak = 0,
    int freezeCount = StreakService.defaultFreezeCount,
    bool freezeUsedToday = false,
    DateTime? lastLogDate,
    DateTime? lastCheckedDate,
  }) {
    return StreakStateSnapshot(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastLogDate: lastLogDate,
      lastCheckedDate: lastCheckedDate,
      freezeUsedToday: freezeUsedToday,
      freezeCount: freezeCount,
    );
  }

  group('StreakService required business rules', () {
    test('Normal day completion increments streak', () {
      final today = DateTime(2026, 4, 6); // Monday

      final result = service.completeGymWorkout(
        today: today,
        streakState: baseState(
          currentStreak: 5,
          longestStreak: 8,
          freezeCount: 3,
          lastLogDate: DateTime(2026, 4, 5),
          lastCheckedDate: today,
        ),
        todayLog: null,
        existingMilestoneTypes: const {},
      );

      expect(result.updatedState.currentStreak, 6);
      expect(result.updatedState.longestStreak, 8);
      expect(result.todayLogUpsert?.workoutComplete, isTrue);
      expect(result.todayLogUpsert?.freezeUsed, isFalse);
    });

    test('Sunday missing log does not consume freeze', () {
      final monday = DateTime(2026, 4, 6); // yesterday is Sunday

      final result = service.checkOnAppOpen(
        today: monday,
        streakState: baseState(
          currentStreak: 12,
          longestStreak: 20,
          freezeCount: 3,
          lastCheckedDate: DateTime(2026, 4, 4),
        ),
        yesterdayLog: null,
      );

      expect(result.freezeConsumedForYesterday, isFalse);
      expect(result.updatedState.freezeCount, 3);
      expect(result.streakReset, isFalse);
      expect(result.yesterdayLogUpsert, isNull);
    });

    test('Missing weekday log consumes one freeze', () {
      final tuesday = DateTime(2026, 4, 7); // yesterday is Monday

      final result = service.checkOnAppOpen(
        today: tuesday,
        streakState: baseState(
          currentStreak: 9,
          longestStreak: 10,
          freezeCount: 3,
          lastCheckedDate: DateTime(2026, 4, 5),
        ),
        yesterdayLog: DailyLogSnapshot(
          logDate: DateTime(2026, 4, 6),
          workoutComplete: false,
          freezeUsed: false,
        ),
      );

      expect(result.freezeConsumedForYesterday, isTrue);
      expect(result.updatedState.freezeCount, 2);
      expect(result.updatedState.freezeUsedToday, isTrue);
      expect(result.streakReset, isFalse);
      expect(result.yesterdayLogUpsert?.workoutComplete, isFalse);
      expect(result.yesterdayLogUpsert?.freezeUsed, isTrue);
    });

    test('Missing weekday with 0 freezes resets streak', () {
      final tuesday = DateTime(2026, 4, 7);

      final result = service.checkOnAppOpen(
        today: tuesday,
        streakState: baseState(
          currentStreak: 9,
          longestStreak: 20,
          freezeCount: 0,
          lastCheckedDate: DateTime(2026, 4, 5),
        ),
        yesterdayLog: DailyLogSnapshot(
          logDate: DateTime(2026, 4, 6),
          workoutComplete: false,
          freezeUsed: false,
        ),
      );

      expect(result.streakReset, isTrue);
      expect(result.updatedState.currentStreak, 0);
      expect(result.updatedState.freezeCount, 0);
      expect(result.freezeConsumedForYesterday, isFalse);
      expect(result.yesterdayLogUpsert, isNull);
    });

    test('Milestone at day 15 awards +2 freezes', () {
      final today = DateTime(2026, 4, 8);

      final result = service.completeGymWorkout(
        today: today,
        streakState: baseState(
          currentStreak: 14,
          longestStreak: 14,
          freezeCount: 3,
          lastCheckedDate: today,
        ),
        todayLog: null,
        existingMilestoneTypes: const {},
      );

      expect(result.updatedState.currentStreak, 15);
      expect(result.updatedState.freezeCount, 5);
      expect(result.awardedMilestoneType, 'streak_15');
      expect(result.freezeBonusAwarded, 2);
    });

    test('Milestone not double-awarded', () {
      final today = DateTime(2026, 4, 8);

      final result = service.completeGymWorkout(
        today: today,
        streakState: baseState(
          currentStreak: 14,
          longestStreak: 14,
          freezeCount: 3,
          lastCheckedDate: today,
        ),
        todayLog: null,
        existingMilestoneTypes: const {'streak_15'},
      );

      expect(result.updatedState.currentStreak, 15);
      expect(result.updatedState.freezeCount, 3);
      expect(result.awardedMilestoneType, isNull);
      expect(result.freezeBonusAwarded, 0);
    });

    test('Freeze returned when workout completed same day freeze was used', () {
      final today = DateTime(2026, 4, 7);

      final result = service.completeGymWorkout(
        today: today,
        streakState: baseState(
          currentStreak: 5,
          longestStreak: 9,
          freezeCount: 2,
          freezeUsedToday: true,
          lastCheckedDate: today,
        ),
        todayLog: null,
        existingMilestoneTypes: const {},
      );

      expect(result.returnedFreeze, isTrue);
      expect(result.updatedState.freezeCount, 3);
      expect(result.updatedState.freezeUsedToday, isFalse);
      expect(result.updatedState.currentStreak, 6);
      expect(result.todayLogUpsert?.workoutComplete, isTrue);
      expect(result.todayLogUpsert?.freezeUsed, isFalse);
    });
  });
}
