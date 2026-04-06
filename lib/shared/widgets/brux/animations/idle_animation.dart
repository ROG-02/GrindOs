// lib/shared/widgets/brux/animations/idle_animation.dart
import 'dart:math' as math;
import 'package:flutter/animation.dart';

class IdleAnimationValues {
  const IdleAnimationValues({
    required this.breathScale,
    required this.armSwing,
    required this.eyeBlink,
    required this.headBob,
  });

  final double breathScale;
  final double armSwing;
  final double eyeBlink;
  final double headBob;
}

/// Build idle animation values from normalized time t (0.0 - 1.0)
/// Uses smooth sine waves for organic breathing and movement
IdleAnimationValues buildIdleValues(double t) {
  // Smooth breathing cycle (4 seconds mapped to 0-1)
  final breathPhase = math.sin(t * math.pi * 2) * 0.5 + 0.5;
  final breathScale = 1.0 + (breathPhase * 0.015);

  // Subtle arm swing (slower, offset phase for natural feel)
  final armPhase = math.sin(t * math.pi * 2 / 1.5);
  final armSwing = armPhase * 0.03;

  // Eye blink (quick close/open at specific points in cycle)
  final blinkCycle = (t * 1.3) % 1.0;
  double eyeBlink = 1.0;
  if (blinkCycle > 0.95) {
    // Quick blink at end of cycle
    final blinkPhase = (blinkCycle - 0.95) / 0.05;
    eyeBlink = 1.0 - math.sin(blinkPhase * math.pi);
  }

  // Gentle head bob (very subtle vertical movement)
  final headBob = math.sin(t * math.pi * 2 / 2.0) * 0.005;

  return IdleAnimationValues(
    breathScale: breathScale,
    armSwing: armSwing,
    eyeBlink: eyeBlink,
    headBob: headBob,
  );
}

AnimationController configureIdleController(TickerProvider vsync) {
  return AnimationController(
    vsync: vsync,
    duration: const Duration(milliseconds: 4000), // Longer for smoother cycle
  );
}
