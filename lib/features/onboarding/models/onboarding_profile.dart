enum TrainingGoal {
  buildMuscle,
  loseFat,
  gainStrength,
  stayConsistent,
}

extension TrainingGoalX on TrainingGoal {
  String get storageValue {
    switch (this) {
      case TrainingGoal.buildMuscle:
        return 'build_muscle';
      case TrainingGoal.loseFat:
        return 'lose_fat';
      case TrainingGoal.gainStrength:
        return 'gain_strength';
      case TrainingGoal.stayConsistent:
        return 'stay_consistent';
    }
  }

  String get label {
    switch (this) {
      case TrainingGoal.buildMuscle:
        return 'Build Muscle';
      case TrainingGoal.loseFat:
        return 'Lose Fat';
      case TrainingGoal.gainStrength:
        return 'Gain Strength';
      case TrainingGoal.stayConsistent:
        return 'Stay Consistent';
    }
  }

  String get coachLabel {
    switch (this) {
      case TrainingGoal.buildMuscle:
        return 'hypertrophy and muscle gain';
      case TrainingGoal.loseFat:
        return 'fat loss and body recomposition';
      case TrainingGoal.gainStrength:
        return 'strength progression';
      case TrainingGoal.stayConsistent:
        return 'habit consistency';
    }
  }
}

TrainingGoal? trainingGoalFromStorage(String? value) {
  switch (value) {
    case 'build_muscle':
      return TrainingGoal.buildMuscle;
    case 'lose_fat':
      return TrainingGoal.loseFat;
    case 'gain_strength':
      return TrainingGoal.gainStrength;
    case 'stay_consistent':
      return TrainingGoal.stayConsistent;
    default:
      return null;
  }
}

enum TrainingExperience {
  beginner,
  intermediate,
  advanced,
}

extension TrainingExperienceX on TrainingExperience {
  String get storageValue {
    switch (this) {
      case TrainingExperience.beginner:
        return 'beginner';
      case TrainingExperience.intermediate:
        return 'intermediate';
      case TrainingExperience.advanced:
        return 'advanced';
    }
  }

  String get label {
    switch (this) {
      case TrainingExperience.beginner:
        return 'Beginner';
      case TrainingExperience.intermediate:
        return 'Intermediate';
      case TrainingExperience.advanced:
        return 'Advanced';
    }
  }

  String get coachLabel {
    switch (this) {
      case TrainingExperience.beginner:
        return 'beginner lifter';
      case TrainingExperience.intermediate:
        return 'intermediate lifter';
      case TrainingExperience.advanced:
        return 'advanced lifter';
    }
  }
}

TrainingExperience? trainingExperienceFromStorage(String? value) {
  switch (value) {
    case 'beginner':
      return TrainingExperience.beginner;
    case 'intermediate':
      return TrainingExperience.intermediate;
    case 'advanced':
      return TrainingExperience.advanced;
    default:
      return null;
  }
}

class OnboardingProfile {
  const OnboardingProfile({
    this.displayName = '',
    this.primaryGoal,
    this.experienceLevel,
    this.completedAt,
  });

  final String displayName;
  final TrainingGoal? primaryGoal;
  final TrainingExperience? experienceLevel;
  final DateTime? completedAt;

  bool get isComplete {
    return displayName.trim().isNotEmpty &&
        primaryGoal != null &&
        experienceLevel != null;
  }

  OnboardingProfile copyWith({
    String? displayName,
    TrainingGoal? primaryGoal,
    bool clearPrimaryGoal = false,
    TrainingExperience? experienceLevel,
    bool clearExperienceLevel = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return OnboardingProfile(
      displayName: displayName ?? this.displayName,
      primaryGoal: clearPrimaryGoal ? null : (primaryGoal ?? this.primaryGoal),
      experienceLevel: clearExperienceLevel
          ? null
          : (experienceLevel ?? this.experienceLevel),
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }
}
