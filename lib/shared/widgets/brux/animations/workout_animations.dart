// lib/shared/widgets/brux/animations/workout_animations.dart
import 'package:grindos/shared/widgets/brux/brux_state.dart';

class WorkoutAnimationValues {
  const WorkoutAnimationValues({
    required this.leftArmRotation,
    required this.rightArmRotation,
    required this.torsoLean,
    required this.legBend,
  });

  final double leftArmRotation;
  final double rightArmRotation;
  final double torsoLean;
  final double legBend;
}

WorkoutAnimationValues buildWorkoutValues({
  required BruxState state,
  required double t,
}) {
  switch (state) {
    case BruxState.upperA:
    case BruxState.upperC:
      return WorkoutAnimationValues(
        leftArmRotation: -0.8 + (1.6 * t),
        rightArmRotation: -0.8 + (1.6 * t),
        torsoLean: 0.02,
        legBend: 0.15,
      );
    case BruxState.upperB:
      return WorkoutAnimationValues(
        leftArmRotation: -0.4 + (0.8 * t),
        rightArmRotation: -0.4 + (0.8 * t),
        torsoLean: 0.12,
        legBend: 0.28,
      );
    case BruxState.lowerA:
    case BruxState.lowerB:
    case BruxState.lowerC:
      return WorkoutAnimationValues(
        leftArmRotation: -0.1,
        rightArmRotation: 0.1,
        torsoLean: 0.18,
        legBend: 0.45 - (0.3 * t),
      );
    case BruxState.armDay:
      return WorkoutAnimationValues(
        leftArmRotation: -0.9 + (1.8 * t),
        rightArmRotation: 0.2,
        torsoLean: 0.01,
        legBend: 0.12,
      );
    default:
      return const WorkoutAnimationValues(
        leftArmRotation: 0,
        rightArmRotation: 0,
        torsoLean: 0,
        legBend: 0,
      );
  }
}
