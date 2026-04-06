// lib/core/constants/durations.dart
import 'package:flutter/animation.dart';

/// GrindOS Animation Durations & Curves
class AppDurations {
  AppDurations._();

  static const Duration instant = Duration(milliseconds: 50);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);

  static const Duration pageTransition = Duration(milliseconds: 300);
  static const Duration modalTransition = Duration(milliseconds: 250);

  static const Duration bruxIdle = Duration(milliseconds: 1500);
  static const Duration bruxReaction = Duration(milliseconds: 900);
  static const Duration bruxCelebration = Duration(milliseconds: 1200);

  static const Duration progressBar = Duration(milliseconds: 800);
  static const Duration countUp = Duration(milliseconds: 1000);
  static const Duration streakReveal = Duration(milliseconds: 600);
  static const Duration xpGain = Duration(milliseconds: 500);

  static const Duration buttonPress = Duration(milliseconds: 100);
  static const Duration shimmer = Duration(milliseconds: 1500);
  static const Duration splashScreen = Duration(milliseconds: 2000);
}

class AppCurves {
  AppCurves._();

  static const Curve standard = Curves.easeInOut;
  static const Curve enter = Curves.easeOut;
  static const Curve exit = Curves.easeIn;
  static const Curve bounce = Curves.elasticOut;
  static const Curve overshoot = Curves.easeOutBack;
  static const Curve decelerate = Curves.decelerate;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve bruxBounce = Curves.elasticOut;
  static const Curve bruxBreathing = Curves.easeInOut;
  static const Curve progressFill = Curves.easeOutCubic;
}
