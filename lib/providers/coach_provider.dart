// Drift migration note (not auto-applied):
// ALTER TABLE users ADD COLUMN last_ai_analysis TEXT;
// Existing local schema currently uses users.analysis_cache (TEXT) and users.last_analyzed_at.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grindos/data/local/app_database.dart';
import 'package:grindos/data/local/database_provider.dart';
import 'package:grindos/features/onboarding/services/onboarding_profile_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum CoachCategory {
  insight,
  pattern,
  hype,
  recovery,
  nutrition,
}

extension CoachCategoryX on CoachCategory {
  String get key {
    switch (this) {
      case CoachCategory.insight:
        return 'insight';
      case CoachCategory.pattern:
        return 'pattern';
      case CoachCategory.hype:
        return 'hype';
      case CoachCategory.recovery:
        return 'recovery';
      case CoachCategory.nutrition:
        return 'nutrition';
    }
  }

  String get title {
    switch (this) {
      case CoachCategory.insight:
        return "Today's Insight";
      case CoachCategory.pattern:
        return 'Pattern Analysis';
      case CoachCategory.hype:
        return 'Hype Me Up';
      case CoachCategory.recovery:
        return 'Recovery Protocol';
      case CoachCategory.nutrition:
        return 'Nutrition Coach';
    }
  }
}

enum CoachResponseState {
  idle,
  loading,
  cached,
  fresh,
  error,
}

class CoachState {
  const CoachState({
    required this.selected,
    required this.responseState,
    required this.responseText,
    required this.errorMessage,
    required this.cachedDaysAgo,
    required this.updatedAt,
  });

  final CoachCategory selected;
  final CoachResponseState responseState;
  final String? responseText;
  final String? errorMessage;
  final int? cachedDaysAgo;
  final DateTime? updatedAt;

  CoachState copyWith({
    CoachCategory? selected,
    CoachResponseState? responseState,
    String? responseText,
    bool clearResponseText = false,
    String? errorMessage,
    bool clearError = false,
    int? cachedDaysAgo,
    bool clearCachedDays = false,
    DateTime? updatedAt,
    bool clearUpdatedAt = false,
  }) {
    return CoachState(
      selected: selected ?? this.selected,
      responseState: responseState ?? this.responseState,
      responseText:
          clearResponseText ? null : (responseText ?? this.responseText),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      cachedDaysAgo:
          clearCachedDays ? null : (cachedDaysAgo ?? this.cachedDaysAgo),
      updatedAt: clearUpdatedAt ? null : (updatedAt ?? this.updatedAt),
    );
  }
}

class CoachNotifier extends StateNotifier<CoachState> {
  CoachNotifier({
    required AppDatabase database,
    required SupabaseClient supabase,
    required String userId,
  })  : _database = database,
        _supabase = supabase,
        _userId = userId,
        super(
          const CoachState(
            selected: CoachCategory.insight,
            responseState: CoachResponseState.idle,
            responseText: null,
            errorMessage: null,
            cachedDaysAgo: null,
            updatedAt: null,
          ),
        ) {
    loadCategory(CoachCategory.insight);
  }

  final AppDatabase _database;
  final SupabaseClient _supabase;
  final String _userId;
  final OnboardingProfileService _onboardingProfileService =
      OnboardingProfileService();

  Future<void> loadCategory(CoachCategory category) async {
    state = state.copyWith(
      selected: category,
      responseState: CoachResponseState.loading,
      clearError: true,
      clearCachedDays: true,
    );

    try {
      final user = await _database.getUserById(_userId);
      final cacheMap = _decodeCacheMap(user?.analysisCache);
      final now = DateTime.now();
      final lastAnalyzedAt = user?.lastAnalyzedAt;

      final hasRecentCache =
          lastAnalyzedAt != null && now.difference(lastAnalyzedAt).inDays < 7;
      final cachedText = cacheMap[category.key];

      if (hasRecentCache &&
          cachedText != null &&
          cachedText.trim().isNotEmpty) {
        state = state.copyWith(
          responseState: CoachResponseState.cached,
          responseText: cachedText,
          cachedDaysAgo: now.difference(lastAnalyzedAt).inDays,
          updatedAt: lastAnalyzedAt,
        );
        return;
      }

      if (kDebugMode) {
        final debugText = _debugResponse(category);
        cacheMap[category.key] = debugText;
        await _persistCache(cacheMap, now);

        state = state.copyWith(
          responseState: CoachResponseState.fresh,
          responseText: debugText,
          updatedAt: now,
          clearCachedDays: true,
        );
        return;
      }

      final prompt = await _buildPrompt(category);
      final response = await _supabase.functions.invoke(
        'gemini-coach',
        body: <String, dynamic>{
          'prompt': prompt,
          'category': category.key,
        },
      );

      final data = response.data;
      final text = _extractText(data);
      if (text == null || text.trim().isEmpty) {
        throw Exception('Coach response was empty');
      }

      cacheMap[category.key] = text.trim();
      await _persistCache(cacheMap, now);

      state = state.copyWith(
        responseState: CoachResponseState.fresh,
        responseText: text.trim(),
        updatedAt: now,
        clearCachedDays: true,
      );
    } catch (error) {
      state = state.copyWith(
        responseState: CoachResponseState.error,
        errorMessage: 'Coach unavailable right now. Tap retry.',
      );
    }
  }

  Future<void> retry() => loadCategory(state.selected);

  Future<void> _persistCache(Map<String, String> cacheMap, DateTime now) async {
    await _database.upsertUser(
      UsersCompanion(
        id: Value(_userId),
        analysisCache: Value(jsonEncode(cacheMap)),
        lastAnalyzedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  String? _extractText(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      final text = responseData['text'];
      if (text is String) {
        return text;
      }
    }
    if (responseData is String) {
      return responseData;
    }
    return null;
  }

  Map<String, String> _decodeCacheMap(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return <String, String>{};
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded.map(
          (key, value) => MapEntry(key, value?.toString() ?? ''),
        );
      }
    } catch (_) {
      // Ignore malformed cache and reset.
    }

    return <String, String>{};
  }

  String _debugResponse(CoachCategory category) {
    switch (category) {
      case CoachCategory.insight:
        return 'Debug insight: You are most consistent when you complete workout + walk on the same day. Keep stacking habits.';
      case CoachCategory.pattern:
        return 'Debug pattern: Last 7 days show strongest completion on training days. Diet logging lags behind by 2 days on average.';
      case CoachCategory.hype:
        return 'Debug hype: Your streak momentum is real. One focused session today keeps the chain alive. Own the day.';
      case CoachCategory.recovery:
        return 'Debug recovery: Keep intensity at 7/10 today, prioritize sleep, and include a 10-minute cooldown.';
      case CoachCategory.nutrition:
        return 'Debug nutrition: Hit protein target across 3 meals and add carbs around workout for better training output.';
    }
  }

  Future<String> _buildPrompt(CoachCategory category) async {
    switch (category) {
      case CoachCategory.insight:
        return _buildInsightPrompt();
      case CoachCategory.pattern:
        return _buildPatternPrompt();
      case CoachCategory.hype:
        return _buildHypePrompt();
      case CoachCategory.recovery:
        return _buildRecoveryPrompt();
      case CoachCategory.nutrition:
        return _buildNutritionPrompt();
    }
  }

  Future<String> _buildUserProfileContext() async {
    final profile = await _onboardingProfileService.getProfile();
    final user = await _database.getUserById(_userId);

    final profileName = profile.displayName.trim();
    final dbName = user?.displayName?.trim() ?? '';
    final displayName = profileName.isNotEmpty ? profileName : dbName;
    final goal = profile.primaryGoal?.coachLabel;
    final experience = profile.experienceLevel?.coachLabel;

    if (displayName.isEmpty && goal == null && experience == null) {
      return 'User profile context: unavailable.';
    }

    return '''
User profile context:
Name: ${displayName.isEmpty ? 'not set' : displayName}
Primary goal: ${goal ?? 'not set'}
Experience level: ${experience ?? 'not set'}
''';
  }

  Future<String> _buildInsightPrompt() async {
    final today = DateTime.now();
    final todayLog = await _database.getDailyLog(_userId, today);
    final streak = await _database.getStreakState(_userId);
    final profileContext = await _buildUserProfileContext();

    final completedTasks = <bool>[
      todayLog?.workoutComplete ?? false,
      todayLog?.walkDone ?? false,
      todayLog?.dietLogged ?? false,
      todayLog?.moodScore != null,
      todayLog?.readingDone ?? false,
    ].where((value) => value).length;

    return '''
You are GrindOS coach. Give a concise insight in under 120 words.
$profileContext
Date: ${today.toIso8601String().split('T').first}
Day of week: ${_dayName(today.weekday)}
Today's completed tasks: $completedTasks/5
Current streak: ${streak?.currentStreak ?? 0}
Tone: practical, motivating, specific.
''';
  }

  Future<String> _buildPatternPrompt() async {
    final logs = await _last7Logs();
    final days = logs.length;
    final profileContext = await _buildUserProfileContext();

    int workout = 0;
    int walk = 0;
    int diet = 0;
    int mood = 0;
    int read = 0;

    for (final log in logs) {
      if (log.workoutComplete) workout += 1;
      if (log.walkDone) walk += 1;
      if (log.dietLogged) diet += 1;
      if (log.moodScore != null) mood += 1;
      if (log.readingDone) read += 1;
    }

    String pct(int done) {
      if (days == 0) return '0%';
      return '${((done / days) * 100).round()}%';
    }

    return '''
Analyze 7-day completion patterns and give 3 actionable bullets.
$profileContext
Window size: $days days
Workout completion rate: ${pct(workout)}
Walk completion rate: ${pct(walk)}
Diet logging rate: ${pct(diet)}
Mood logging rate: ${pct(mood)}
Read completion rate: ${pct(read)}
Keep response under 140 words.
''';
  }

  Future<String> _buildHypePrompt() async {
    final streak = await _database.getStreakState(_userId);
    final todaySession = _sessionNameForToday(DateTime.now().weekday);
    final profileContext = await _buildUserProfileContext();

    return '''
Create a short motivational message with confident coach tone.
$profileContext
Current streak: ${streak?.currentStreak ?? 0}
Longest streak: ${streak?.longestStreak ?? 0}
Today's session: $todaySession
Max length: 90 words.
''';
  }

  Future<String> _buildRecoveryPrompt() async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayLog = await _database.getDailyLog(_userId, yesterday);
    final todaySession = _sessionNameForToday(DateTime.now().weekday);
    final profileContext = await _buildUserProfileContext();

    final sorenessProxy = yesterdayLog?.energyScore;
    final sorenessText = sorenessProxy == null
        ? 'not logged'
        : '$sorenessProxy/5 (from energy score proxy)';

    return '''
Write a recovery protocol for today.
$profileContext
Yesterday soreness level: $sorenessText
Today's session: $todaySession
Keep it practical with warmup, intensity target, and cooldown.
''';
  }

  Future<String> _buildNutritionPrompt() async {
    final today = DateTime.now();
    final todayLog = await _database.getDailyLog(_userId, today);
    final profileContext = await _buildUserProfileContext();

    final mealsLogged = todayLog?.dietLogged == true ? 'yes' : 'no';
    final trainingDayType = _trainingDayType(today.weekday);

    return '''
Generate nutrition guidance for the day.
$profileContext
Meals logged today: $mealsLogged
Training day type: $trainingDayType
Use concise coaching tone with one simple checklist.
''';
  }

  Future<List<DailyLog>> _last7Logs() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));

    final query = _database.select(_database.dailyLogs)
      ..where(
        (t) =>
            t.userId.equals(_userId) &
            t.logDate.isBiggerOrEqualValue(start) &
            t.logDate.isSmallerThanValue(start.add(const Duration(days: 7))),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.logDate)]);

    return query.get();
  }

  String _dayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Monday';
      case DateTime.tuesday:
        return 'Tuesday';
      case DateTime.wednesday:
        return 'Wednesday';
      case DateTime.thursday:
        return 'Thursday';
      case DateTime.friday:
        return 'Friday';
      case DateTime.saturday:
        return 'Saturday';
      case DateTime.sunday:
        return 'Sunday';
      default:
        return 'Unknown';
    }
  }

  String _sessionNameForToday(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Upper A - Push';
      case DateTime.tuesday:
        return 'Lower A - Quads';
      case DateTime.wednesday:
        return 'Upper B - Pull';
      case DateTime.thursday:
        return 'Lower B - Posterior';
      case DateTime.friday:
        return 'Upper C - Shoulders';
      case DateTime.saturday:
        return 'Lower C - Glutes';
      default:
        return 'Rest Day';
    }
  }

  String _trainingDayType(int weekday) {
    if (weekday == DateTime.sunday) {
      return 'rest';
    }
    if (weekday.isEven) {
      return 'lower body';
    }
    return 'upper body';
  }
}

final coachProvider = StateNotifierProvider<CoachNotifier, CoachState>((ref) {
  final db = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  final supabase = Supabase.instance.client;

  return CoachNotifier(database: db, supabase: supabase, userId: userId);
});
