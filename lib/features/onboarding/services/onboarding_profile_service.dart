import 'package:shared_preferences/shared_preferences.dart';

import '../models/onboarding_profile.dart';

class OnboardingProfileService {
  static const _displayNameKey = 'onboarding.display_name';
  static const _primaryGoalKey = 'onboarding.primary_goal';
  static const _experienceLevelKey = 'onboarding.experience_level';
  static const _completedAtKey = 'onboarding.completed_at';

  Future<OnboardingProfile> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final completedAtRaw = prefs.getString(_completedAtKey);

    return OnboardingProfile(
      displayName: prefs.getString(_displayNameKey) ?? '',
      primaryGoal: trainingGoalFromStorage(prefs.getString(_primaryGoalKey)),
      experienceLevel: trainingExperienceFromStorage(
        prefs.getString(_experienceLevelKey),
      ),
      completedAt:
          completedAtRaw == null ? null : DateTime.tryParse(completedAtRaw),
    );
  }

  Future<void> saveProfile({
    required String displayName,
    required TrainingGoal primaryGoal,
    required TrainingExperience experienceLevel,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final sanitizedDisplayName = displayName.trim();

    await prefs.setString(_displayNameKey, sanitizedDisplayName);
    await prefs.setString(_primaryGoalKey, primaryGoal.storageValue);
    await prefs.setString(_experienceLevelKey, experienceLevel.storageValue);
    await prefs.setString(
        _completedAtKey, DateTime.now().toUtc().toIso8601String());
  }

  Future<void> saveDisplayName(String displayName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_displayNameKey, displayName.trim());
  }
}
