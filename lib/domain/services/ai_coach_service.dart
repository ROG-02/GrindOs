// lib/domain/services/ai_coach_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class CoachAnalysis {
  const CoachAnalysis({required this.text, required this.lastAnalyzedAt});

  final String text;
  final DateTime? lastAnalyzedAt;
}

class AICoachService {
  AICoachService(this._supabase);

  final SupabaseClient _supabase;

  Future<int> getLoggedDaysCount(String userId) async {
    final rows = await _supabase
        .from('daily_logs')
        .select('id')
        .eq('user_id', userId);
    return (rows as List).length;
  }

  Future<CoachAnalysis?> loadCachedAnalysis(String userId) async {
    final rows = await _supabase
        .from('users')
        .select('last_analyzed_at, analysis_cache')
        .eq('id', userId)
        .limit(1);

    if ((rows as List).isEmpty) {
      return null;
    }

    final row = Map<String, dynamic>.from(rows.first as Map);
    final cacheText = row['analysis_cache'] as String?;
    final lastAnalyzedAtRaw = row['last_analyzed_at'] as String?;

    if (cacheText == null || cacheText.isEmpty) {
      return null;
    }

    return CoachAnalysis(
      text: cacheText,
      lastAnalyzedAt: lastAnalyzedAtRaw == null
          ? null
          : DateTime.tryParse(lastAnalyzedAtRaw),
    );
  }

  Future<CoachAnalysis> requestAnalysis(String userId) async {
    final response = await _supabase.functions.invoke(
      'ai-coach',
      body: <String, dynamic>{'user_id': userId},
    );

    final data = response.data;
    String text;
    if (data is Map && data['analysis'] is String) {
      text = data['analysis'] as String;
    } else if (data is String) {
      text = data;
    } else {
      text = 'Analysis complete. Keep training with intent this week.';
    }

    final now = DateTime.now();
    await _supabase.from('users').upsert(<String, dynamic>{
      'id': userId,
      'last_analyzed_at': now.toIso8601String(),
      'analysis_cache': text,
      'updated_at': now.toIso8601String(),
    });

    return CoachAnalysis(text: text, lastAnalyzedAt: now);
  }
}
