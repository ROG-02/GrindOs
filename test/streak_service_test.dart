// test/streak_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:grindos/domain/services/streak_service.dart';

void main() {
  late StreakService service;

  setUp(() {
    service = StreakService();
  });

  group('StreakService.isSunday', () {
    test('returns true for Sunday', () {
      final sunday = DateTime(2024, 1, 7);
      expect(StreakService.isSunday(sunday), isTrue);
    });

    test('returns false for Monday', () {
      final monday = DateTime(2024, 1, 8);
      expect(StreakService.isSunday(monday), isFalse);
    });

    test('returns false for Saturday', () {
      final saturday = DateTime(2024, 1, 6);
      expect(StreakService.isSunday(saturday), isFalse);
    });
  });

  group('StreakService.dateOnly', () {
    test('removes time component', () {
      final dateTime = DateTime(2024, 1, 15, 14, 30, 45);
      final dateOnly = StreakService.dateOnly(dateTime);
      expect(dateOnly.hour, 0);
      expect(dateOnly.minute, 0);
      expect(dateOnly.second, 0);
      expect(dateOnly.day, 15);
    });
  });

  group('StreakService.daysBetween', () {
    test('returns 0 for same day', () {
      final date = DateTime(2024, 1, 15);
      expect(StreakService.daysBetween(date, date), 0);
    });

    test('returns 1 for consecutive days', () {
      final from = DateTime(2024, 1, 15);
      final to = DateTime(2024, 1, 16);
      expect(StreakService.daysBetween(from, to), 1);
    });

    test('returns 7 for one week apart', () {
      final from = DateTime(2024, 1, 1);
      final to = DateTime(2024, 1, 8);
      expect(StreakService.daysBetween(from, to), 7);
    });

    test('ignores time component', () {
      final from = DateTime(2024, 1, 15, 23, 59);
      final to = DateTime(2024, 1, 16, 0, 1);
      expect(StreakService.daysBetween(from, to), 1);
    });
  });

  group('StreakService.processWorkoutComplete', () {
    test('increments streak by 1', () {
      final result = service.processWorkoutComplete(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 6);
    });

    test('updates longest streak when current exceeds it', () {
      final result = service.processWorkoutComplete(
        currentStreak: 10,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.longestStreak, 11);
    });

    test('does not update longest streak when current is lower', () {
      final result = service.processWorkoutComplete(
        currentStreak: 5,
        longestStreak: 20,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.longestStreak, 20);
    });

    test('returns freeze crystal if gym completed after freeze used today', () {
      final result = service.processWorkoutComplete(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 2,
        lastGymDate: DateTime(2024, 1, 13),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: true,
        existingMilestones: {},
      );
      expect(result.freezeCount, 3);
      expect(result.freezeUsedToday, isFalse);
    });

    test('does not exceed max freeze crystals when returning freeze', () {
      final result = service.processWorkoutComplete(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 7,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: true,
        existingMilestones: {},
      );
      expect(result.freezeCount, 7);
    });

    test('no change if already logged today', () {
      final today = DateTime(2024, 1, 15);
      final result = service.processWorkoutComplete(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: today,
        todayDate: today,
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 5);
    });

    test('awards milestone at 7 days', () {
      final result = service.processWorkoutComplete(
        currentStreak: 6,
        longestStreak: 6,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 7);
      expect(result.milestoneReached, 7);
    });

    test('awards milestone at 15 days with +2 freeze bonus', () {
      final result = service.processWorkoutComplete(
        currentStreak: 14,
        longestStreak: 14,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 15);
      expect(result.milestoneReached, 15);
      expect(result.freezeCount, 5);
    });

    test('does not re-award existing milestone', () {
      final result = service.processWorkoutComplete(
        currentStreak: 6,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {7},
      );
      expect(result.newStreak, 7);
      expect(result.milestoneReached, isNull);
    });

    test('freeze bonus capped at max 7', () {
      final result = service.processWorkoutComplete(
        currentStreak: 14,
        longestStreak: 14,
        freezeCount: 6,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        freezeWasUsedToday: false,
        existingMilestones: {},
      );
      expect(result.freezeCount, 7);
    });
  });

  group('StreakService.checkStreakOnAppOpen', () {
    test('no change if gym completed today', () {
      final result = service.checkStreakOnAppOpen(
        currentStreak: 10,
        longestStreak: 15,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 15),
        todayDate: DateTime(2024, 1, 15),
        gymCompletedToday: true,
        existingMilestones: {},
      );
      expect(result.newStreak, 10);
      expect(result.streakBroken, isFalse);
    });

    test('no penalty for new user with null lastGymDate', () {
      final result = service.checkStreakOnAppOpen(
        currentStreak: 0,
        longestStreak: 0,
        freezeCount: 3,
        lastGymDate: null,
        todayDate: DateTime(2024, 1, 15),
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 0);
      expect(result.streakBroken, isFalse);
    });

    test('streak continues if last gym was yesterday', () {
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: DateTime(2024, 1, 14),
        todayDate: DateTime(2024, 1, 15),
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 5);
      expect(result.streakBroken, isFalse);
    });

    test('Sunday missed does not consume freeze', () {
      final friday = DateTime(2024, 1, 5);
      final monday = DateTime(2024, 1, 8);
      
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: friday,
        todayDate: monday,
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.freezeCount, 2);
      expect(result.streakBroken, isFalse);
    });

    test('freeze consumed for missed non-Sunday day', () {
      final monday = DateTime(2024, 1, 8);
      final wednesday = DateTime(2024, 1, 10);
      
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: monday,
        todayDate: wednesday,
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.freezeCount, 2);
      expect(result.streakBroken, isFalse);
    });

    test('streak breaks when no freeze available', () {
      final monday = DateTime(2024, 1, 8);
      final wednesday = DateTime(2024, 1, 10);
      
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 0,
        lastGymDate: monday,
        todayDate: wednesday,
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 0);
      expect(result.streakBroken, isTrue);
    });

    test('multiple missed days consume multiple freezes', () {
      final monday = DateTime(2024, 1, 8);
      final thursday = DateTime(2024, 1, 11);
      
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: monday,
        todayDate: thursday,
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.freezeCount, 1);
      expect(result.streakBroken, isFalse);
    });

    test('streak breaks when freezes run out mid-gap', () {
      final monday = DateTime(2024, 1, 8);
      final friday = DateTime(2024, 1, 12);
      
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 2,
        lastGymDate: monday,
        todayDate: friday,
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.newStreak, 0);
      expect(result.streakBroken, isTrue);
    });

    test('freezeUsedToday true when freeze used for yesterday', () {
      final monday = DateTime(2024, 1, 8);
      final wednesday = DateTime(2024, 1, 10);
      
      final result = service.checkStreakOnAppOpen(
        currentStreak: 5,
        longestStreak: 10,
        freezeCount: 3,
        lastGymDate: monday,
        todayDate: wednesday,
        gymCompletedToday: false,
        existingMilestones: {},
      );
      expect(result.freezeUsedToday, isTrue);
    });
  });

  group('StreakService.sessionTypeForWeekday', () {
    test('Monday returns upper_a', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.monday), 'upper_a');
    });

    test('Tuesday returns lower_a', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.tuesday), 'lower_a');
    });

    test('Wednesday returns upper_b', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.wednesday), 'upper_b');
    });

    test('Thursday returns lower_b', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.thursday), 'lower_b');
    });

    test('Friday returns upper_c', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.friday), 'upper_c');
    });

    test('Saturday returns lower_c', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.saturday), 'lower_c');
    });

    test('Sunday returns null (rest day)', () {
      expect(StreakService.sessionTypeForWeekday(DateTime.sunday), isNull);
    });
  });

  group('StreakService.sessionDisplayName', () {
    test('upper_a returns UPPER A — PUSH', () {
      expect(StreakService.sessionDisplayName('upper_a'), 'UPPER A — PUSH');
    });

    test('lower_c returns LOWER C — GLUTES', () {
      expect(StreakService.sessionDisplayName('lower_c'), 'LOWER C — GLUTES');
    });

    test('unknown type returns uppercase', () {
      expect(StreakService.sessionDisplayName('custom'), 'CUSTOM');
    });
  });

  group('StreakService.xpRequiredForLevel', () {
    test('level 1 requires 100 XP', () {
      expect(StreakService.xpRequiredForLevel(1), 100);
    });

    test('level 2 requires 150 XP', () {
      expect(StreakService.xpRequiredForLevel(2), 150);
    });

    test('level 3 requires 225 XP', () {
      expect(StreakService.xpRequiredForLevel(3), 225);
    });

    test('level 0 or negative returns 100', () {
      expect(StreakService.xpRequiredForLevel(0), 100);
      expect(StreakService.xpRequiredForLevel(-1), 100);
    });
  });

  group('StreakService.addXp', () {
    test('adds XP without level up', () {
      final result = StreakService.addXp(
        currentXp: 50,
        currentLevel: 1,
        xpToAdd: 25,
      );
      expect(result.xp, 75);
      expect(result.level, 1);
      expect(result.leveledUp, isFalse);
    });

    test('triggers level up when XP exceeds threshold', () {
      final result = StreakService.addXp(
        currentXp: 90,
        currentLevel: 1,
        xpToAdd: 25,
      );
      expect(result.xp, 15);
      expect(result.level, 2);
      expect(result.leveledUp, isTrue);
    });

    test('handles multiple level ups', () {
      final result = StreakService.addXp(
        currentXp: 90,
        currentLevel: 1,
        xpToAdd: 300,
      );
      expect(result.level, 3);
      expect(result.xp, 140);
      expect(result.leveledUp, isTrue);
    });

    test('clamps negative XP to 0', () {
      final result = StreakService.addXp(
        currentXp: 10,
        currentLevel: 1,
        xpToAdd: -50,
      );
      expect(result.xp, 0);
      expect(result.level, 1);
    });
  });

  group('Milestone constants', () {
    test('milestones are correctly defined', () {
      expect(StreakService.milestones, [7, 15, 20, 30, 40, 50, 60, 75]);
    });

    test('freeze bonus milestones are subset of milestones', () {
      for (final bonus in StreakService.freezeBonusMilestones) {
        expect(StreakService.milestones, contains(bonus));
      }
    });

    test('default freeze count is 3', () {
      expect(StreakService.defaultFreezeCount, 3);
    });

    test('max freeze count is 7', () {
      expect(StreakService.maxFreezeCount, 7);
    });
  });
}
