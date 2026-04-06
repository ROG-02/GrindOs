// lib/features/coach/providers/coach_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grindos/domain/services/ai_coach_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoachState {
  const CoachState({
    required this.analysis,
    required this.lastAnalyzedAt,
    required this.isLoading,
    required this.errorMessage,
    required this.isUnlocked,
  });

  final String? analysis;
  final DateTime? lastAnalyzedAt;
  final bool isLoading;
  final String? errorMessage;
  final bool isUnlocked;

  bool get hasFreshAnalysis {
    if (lastAnalyzedAt == null) {
      return false;
    }
    return DateTime.now().difference(lastAnalyzedAt!).inDays < 7;
  }

  bool get canRequestAnalysis => isUnlocked && !hasFreshAnalysis && !isLoading;

  CoachState copyWith({
    String? analysis,
    bool clearAnalysis = false,
    DateTime? lastAnalyzedAt,
    bool clearLastAnalyzedAt = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    bool? isUnlocked,
  }) {
    return CoachState(
      analysis: clearAnalysis ? null : (analysis ?? this.analysis),
      lastAnalyzedAt: clearLastAnalyzedAt
          ? null
          : (lastAnalyzedAt ?? this.lastAnalyzedAt),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

class CoachController extends StateNotifier<CoachState> {
  CoachController({required AICoachService service, required String userId})
    : _service = service,
      _userId = userId,
      super(
        const CoachState(
          analysis: null,
          lastAnalyzedAt: null,
          isLoading: true,
          errorMessage: null,
          isUnlocked: false,
        ),
      ) {
    load();
  }

  final AICoachService _service;
  final String _userId;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final loggedDays = await _service.getLoggedDaysCount(_userId);
      final cached = await _service.loadCachedAnalysis(_userId);

      state = state.copyWith(
        isLoading: false,
        isUnlocked: loggedDays >= 7,
        analysis: cached?.text,
        lastAnalyzedAt: cached?.lastAnalyzedAt,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Analysis unavailable. Showing last result.',
      );
    }
  }

  Future<void> requestAnalysis() async {
    if (!state.canRequestAnalysis) {
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final analysis = await _service.requestAnalysis(_userId);
      state = state.copyWith(
        isLoading: false,
        analysis: analysis.text,
        lastAnalyzedAt: analysis.lastAnalyzedAt,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Analysis unavailable. Showing last result.',
      );
    }
  }
}

final aiCoachServiceProvider = Provider<AICoachService>(
  (ref) => AICoachService(Supabase.instance.client),
);

final coachProvider =
    StateNotifierProvider.family<CoachController, CoachState, String>((
      ref,
      userId,
    ) {
      final service = ref.watch(aiCoachServiceProvider);
      return CoachController(service: service, userId: userId);
    });
