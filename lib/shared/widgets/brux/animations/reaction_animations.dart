// lib/shared/widgets/brux/animations/reaction_animations.dart
import 'package:grindos/shared/widgets/brux/brux_state.dart';

class ReactionAnimationValues {
  const ReactionAnimationValues({
    required this.bodyTilt,
    required this.yOffset,
    required this.scale,
    required this.shiver,
  });

  final double bodyTilt;
  final double yOffset;
  final double scale;
  final double shiver;
}

ReactionAnimationValues buildReactionValues({
  required BruxState state,
  required double t,
}) {
  switch (state) {
    case BruxState.sunday:
      return ReactionAnimationValues(
        bodyTilt: -0.1,
        yOffset: 6,
        scale: 1,
        shiver: 0,
      );
    case BruxState.atRisk:
      return ReactionAnimationValues(
        bodyTilt: -0.1 + (0.2 * t),
        yOffset: 0,
        scale: 1,
        shiver: 3 * (t < 0.5 ? t : (1 - t)),
      );
    case BruxState.dayComplete:
      return ReactionAnimationValues(
        bodyTilt: -0.06 + (0.12 * t),
        yOffset: -12 * (t < 0.5 ? t : (1 - t)),
        scale: 1 + (0.06 * t),
        shiver: 0,
      );
    case BruxState.freezeActive:
      return ReactionAnimationValues(
        bodyTilt: 0,
        yOffset: 0,
        scale: 1,
        shiver: 1.2 * (t < 0.5 ? t : (1 - t)),
      );
    case BruxState.streakBroken:
      return ReactionAnimationValues(
        bodyTilt: 0.5,
        yOffset: 18 * t,
        scale: 1 - (0.22 * t),
        shiver: 0,
      );
    case BruxState.milestone:
      return ReactionAnimationValues(
        bodyTilt: -0.2 + (0.4 * t),
        yOffset: -18 * (t < 0.5 ? t : (1 - t)),
        scale: 1 + (0.08 * t),
        shiver: 0,
      );
    default:
      return const ReactionAnimationValues(
        bodyTilt: 0,
        yOffset: 0,
        scale: 1,
        shiver: 0,
      );
  }
}
