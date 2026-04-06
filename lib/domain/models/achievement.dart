// lib/domain/models/achievement.dart

enum AchievementType {
  // Streak achievements
  streak7('🔥', 'Week Warrior', 'Complete a 7-day streak', 100),
  streak15('🔥', 'Fortnight Force', 'Complete a 15-day streak', 200),
  streak30('🔥', 'Monthly Monster', 'Complete a 30-day streak', 500),
  streak60('🔥', 'Iron Will', 'Complete a 60-day streak', 1000),
  streak100('🔥', 'Century Club', 'Complete a 100-day streak', 2000),

  // Workout achievements
  firstWorkout('💪', 'First Rep', 'Complete your first workout', 25),
  workouts10('💪', 'Getting Serious', 'Complete 10 workouts', 100),
  workouts50('💪', 'Dedicated', 'Complete 50 workouts', 300),
  workouts100('💪', 'Gym Rat', 'Complete 100 workouts', 500),
  workouts250('💪', 'Living Legend', 'Complete 250 workouts', 1000),

  // Weight achievements
  firstPR('🏆', 'Personal Best', 'Set your first personal record', 50),
  pr10('🏆', 'Record Breaker', 'Set 10 personal records', 200),
  pr50('🏆', 'Progress Machine', 'Set 50 personal records', 500),

  // Consistency achievements
  perfectWeek('⭐', 'Perfect Week', 'Complete all workouts in a week', 100),
  perfectMonth('⭐', 'Perfect Month', 'Complete all workouts in a month', 500),

  // Task achievements
  allTasks('✅', 'Completionist', 'Complete all daily tasks', 50),
  allTasks7('✅', 'Balanced Life', 'Complete all daily tasks for 7 days', 200),

  // Level achievements
  level5('🎖️', 'Rising Star', 'Reach level 5', 0),
  level10('🎖️', 'Seasoned Athlete', 'Reach level 10', 0),
  level25('🎖️', 'Elite', 'Reach level 25', 0),
  level50('🎖️', 'Master', 'Reach level 50', 0);

  const AchievementType(this.emoji, this.title, this.description, this.xpReward);

  final String emoji;
  final String title;
  final String description;
  final int xpReward;
}

class Achievement {
  const Achievement({
    required this.type,
    required this.unlockedAt,
  });

  final AchievementType type;
  final DateTime unlockedAt;

  String get emoji => type.emoji;
  String get title => type.title;
  String get description => type.description;
  int get xpReward => type.xpReward;
}

class AchievementProgress {
  const AchievementProgress({
    required this.type,
    required this.current,
    required this.target,
    required this.isUnlocked,
  });

  final AchievementType type;
  final int current;
  final int target;
  final bool isUnlocked;

  double get progress => (current / target).clamp(0.0, 1.0);
}
