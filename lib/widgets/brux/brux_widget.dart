import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:grindos/core/design_system.dart';

/// Canonical BRUX states requested by the animation spec.
enum BruxState {
  idle,
  pushDay,
  pullDay,
  legDay,
  armDay,
  sundayRest,
  atRisk,
  dayComplete,
  freezeActive,
  streakBroken,
  milestone,

  // Legacy aliases kept so existing screens compile while migrating.
  upperA,
  upperB,
  upperC,
  lowerA,
  lowerB,
  lowerC,
  sunday,
}

BruxState _normalizeBruxState(BruxState state) {
  switch (state) {
    case BruxState.upperA:
    case BruxState.upperC:
      return BruxState.pushDay;
    case BruxState.upperB:
      return BruxState.pullDay;
    case BruxState.lowerA:
    case BruxState.lowerB:
    case BruxState.lowerC:
      return BruxState.legDay;
    case BruxState.sunday:
      return BruxState.sundayRest;
    default:
      return state;
  }
}

/// Priority-based state selection logic.
BruxState selectBruxState({
  required int dayOfWeek,
  required bool isStreakAtRisk,
  required bool isDayComplete,
  required bool isFreezeActive,
  required bool isStreakBroken,
  required bool isMilestone,
  required Map<int, String> workoutSchedule,
}) {
  if (isMilestone) {
    return BruxState.milestone;
  }
  if (isStreakBroken) {
    return BruxState.streakBroken;
  }
  if (isFreezeActive) {
    return BruxState.freezeActive;
  }
  if (isDayComplete) {
    return BruxState.dayComplete;
  }
  if (isStreakAtRisk) {
    return BruxState.atRisk;
  }
  if (dayOfWeek == 0) {
    return BruxState.sundayRest;
  }

  final planned = workoutSchedule[dayOfWeek]?.toLowerCase();
  if (planned == 'push') {
    return BruxState.pushDay;
  }
  if (planned == 'pull') {
    return BruxState.pullDay;
  }
  if (planned == 'legs') {
    return BruxState.legDay;
  }
  if (planned == 'arms') {
    return BruxState.armDay;
  }

  return BruxState.idle;
}

class BruxWidget extends StatefulWidget {
  const BruxWidget({
    super.key,
    required this.state,
    this.size = 200,
    this.shouldKeepEventActive,
    this.onReturnToIdleRequested,
    this.onAnimationComplete,
  });

  final BruxState state;
  final double size;

  /// Optional predicate used by event states after one loop.
  final bool Function(BruxState state)? shouldKeepEventActive;

  /// Called when an event state should auto-return to idle.
  final VoidCallback? onReturnToIdleRequested;

  /// Compatibility callback fired when a non-idle animation loop completes.
  final VoidCallback? onAnimationComplete;

  @override
  State<BruxWidget> createState() => _BruxWidgetState();
}

class _BruxWidgetState extends State<BruxWidget> with TickerProviderStateMixin {
  late AnimationController _controller;
  bool _idleForward = true;

  BruxState get _state => _normalizeBruxState(widget.state);

  @override
  void initState() {
    super.initState();
    _controller = _buildController(_state);
    _controller.addStatusListener(_onStatusChanged);
    _startCurrentState();
  }

  @override
  void didUpdateWidget(covariant BruxWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldState = _normalizeBruxState(oldWidget.state);
    if (oldState == _state) {
      return;
    }

    _controller.removeStatusListener(_onStatusChanged);
    _controller.dispose();
    _idleForward = true;
    _controller = _buildController(_state);
    _controller.addStatusListener(_onStatusChanged);
    _startCurrentState();
  }

  AnimationController _buildController(BruxState state) {
    return AnimationController(
      vsync: this,
      duration: _durationForState(state),
      lowerBound: 0,
      upperBound: 1,
    );
  }

  Duration _durationForState(BruxState state) {
    switch (state) {
      case BruxState.idle:
      case BruxState.sundayRest:
        return const Duration(seconds: 2);
      case BruxState.pushDay:
      case BruxState.pullDay:
        return const Duration(seconds: 1);
      case BruxState.legDay:
        return const Duration(milliseconds: 1200);
      case BruxState.armDay:
        return const Duration(milliseconds: 800);
      case BruxState.atRisk:
        return const Duration(milliseconds: 500);
      case BruxState.milestone:
        return const Duration(milliseconds: 600);
      case BruxState.dayComplete:
        return const Duration(milliseconds: 900);
      case BruxState.freezeActive:
        return const Duration(milliseconds: 1400);
      case BruxState.streakBroken:
        return const Duration(milliseconds: 700);
      default:
        return const Duration(seconds: 1);
    }
  }

  bool _isIdleState(BruxState state) {
    return state == BruxState.idle || state == BruxState.sundayRest;
  }

  bool _isOneShotState(BruxState state) {
    return state == BruxState.dayComplete ||
        state == BruxState.milestone ||
        state == BruxState.streakBroken;
  }

  void _startCurrentState() {
    if (_isIdleState(_state)) {
      _controller.value = 0;
      _idleAnimate();
      return;
    }

    _controller.forward(from: 0);
  }

  // Idle animation intentionally moves over long intervals and painter quantizes
  // progress so visible redraws stay low.
  void _idleAnimate() {
    final target = _idleForward ? 1.0 : 0.0;
    _controller
        .animateTo(
      target,
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
    )
        .whenComplete(() {
      if (!mounted || !_isIdleState(_state)) {
        return;
      }
      _idleForward = !_idleForward;
      _idleAnimate();
    });
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) {
      return;
    }

    if (_isIdleState(_state)) {
      return;
    }

    if (_isOneShotState(_state)) {
      // Hold final frame for one-shot states.
      _controller.value = 1.0;
      widget.onAnimationComplete?.call();
      return;
    }

    final shouldContinue = widget.shouldKeepEventActive?.call(_state) ?? true;
    if (!shouldContinue) {
      widget.onAnimationComplete?.call();
      widget.onReturnToIdleRequested?.call();
      return;
    }

    widget.onAnimationComplete?.call();
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final raw = _controller.value;
          final progress =
              _isIdleState(_state) ? (raw * 6).roundToDouble() / 6 : raw;

          return CustomPaint(
            painter: BruxPainter(
              state: _state,
              animValue: progress,
            ),
          );
        },
      ),
    );
  }
}

class BruxPainter extends CustomPainter {
  const BruxPainter({
    required this.state,
    required this.animValue,
  });

  final BruxState state;
  final double animValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final t = animValue;

    final breathe = 1.0 +
        (_isBreathingState(state) ? 0.02 * math.sin(t * math.pi * 2) : 0.0);
    final shake =
        state == BruxState.atRisk ? math.sin(t * math.pi * 16) * 3.5 : 0.0;
    final bodyLean = _bodyLeanForState(state, t);
    final bodyY = _bodyYOffsetForState(state, t);

    canvas.save();
    canvas.translate(center.dx + shake, center.dy + bodyY);

    if (state == BruxState.streakBroken) {
      canvas.rotate(-math.pi / 2.4);
      canvas.translate(-size.width * 0.05, size.height * 0.22);
    } else {
      canvas.rotate(bodyLean);
    }

    canvas.scale(breathe, breathe);

    _drawLegs(canvas, size, state, t);
    _drawBody(canvas, size, t);
    _drawShirt(canvas, size, t);
    _drawArms(canvas, size, state, t);
    _drawHead(canvas, size, t);
    _drawFace(canvas, size, t);
    _drawTattoos(canvas, size, t);

    if (state == BruxState.freezeActive) {
      _drawIceBlock(canvas, size, t);
    }

    if (state == BruxState.dayComplete || state == BruxState.milestone) {
      _drawPulseGlow(canvas, size, t);
    }

    if (state == BruxState.sundayRest) {
      _drawCouch(canvas, size);
    }

    canvas.restore();
  }

  bool _isBreathingState(BruxState s) {
    return s == BruxState.idle ||
        s == BruxState.sundayRest ||
        s == BruxState.dayComplete;
  }

  double _bodyLeanForState(BruxState s, double t) {
    switch (s) {
      case BruxState.pullDay:
        return -0.22;
      case BruxState.legDay:
        return math.sin(t * math.pi * 2) * 0.04;
      case BruxState.pushDay:
        return math.sin(t * math.pi * 2) * 0.03;
      case BruxState.milestone:
        return math.sin(t * math.pi * 2) * 0.06;
      default:
        return 0;
    }
  }

  double _bodyYOffsetForState(BruxState s, double t) {
    switch (s) {
      case BruxState.legDay:
        return 8 * (0.5 - 0.5 * math.cos(t * math.pi * 2));
      case BruxState.milestone:
        return math.sin(t * math.pi * 2) * 4;
      default:
        return 0;
    }
  }

  void _drawBody(Canvas canvas, Size size, double t) {
    final bodyPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width * 0.44,
            height: size.height * 0.48,
          ),
          Radius.circular(size.width * 0.14),
        ),
      );

    final bodyPaint = Paint()..color = AppColors.bruxFur;
    final outline = Paint()
      ..color = AppColors.bruxOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(bodyPath, outline);
  }

  void _drawHead(Canvas canvas, Size size, double animValue) {
    final headCenter = Offset(0, -size.height * 0.24);
    final headRadiusX = size.width * 0.19;
    final headRadiusY = size.height * 0.15;

    final headRect = Rect.fromCenter(
      center: headCenter,
      width: headRadiusX * 2,
      height: headRadiusY * 2,
    );

    final furPaint = Paint()..color = AppColors.bruxFur;
    final outline = Paint()
      ..color = AppColors.bruxOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawOval(headRect, furPaint);
    canvas.drawOval(headRect, outline);

    final earRadius = size.width * 0.055;
    final leftEar = Offset(-size.width * 0.12, -size.height * 0.34);
    final rightEar = Offset(size.width * 0.12, -size.height * 0.34);

    canvas.drawCircle(leftEar, earRadius, furPaint);
    canvas.drawCircle(rightEar, earRadius, furPaint);
    canvas.drawCircle(leftEar, earRadius, outline);
    canvas.drawCircle(rightEar, earRadius, outline);
  }

  void _drawArms(Canvas canvas, Size size, BruxState state, double animValue) {
    final leftPivot = Offset(-size.width * 0.23, -size.height * 0.05);
    final rightPivot = Offset(size.width * 0.23, -size.height * 0.05);

    final armSize = Size(size.width * 0.11, size.height * 0.24);
    final armPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero,
              width: armSize.width,
              height: armSize.height),
          const Radius.circular(16),
        ),
      );

    final furPaint = Paint()..color = AppColors.bruxFur;
    final outline = Paint()
      ..color = AppColors.bruxOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final angles = _armAngles(state, animValue);

    canvas.save();
    canvas.translate(leftPivot.dx, leftPivot.dy);
    canvas.rotate(angles.$1);
    canvas.drawPath(armPath, furPaint);
    canvas.drawPath(armPath, outline);
    canvas.restore();

    canvas.save();
    canvas.translate(rightPivot.dx, rightPivot.dy);
    canvas.rotate(angles.$2);
    canvas.drawPath(armPath, furPaint);
    canvas.drawPath(armPath, outline);
    canvas.restore();
  }

  (double, double) _armAngles(BruxState s, double t) {
    switch (s) {
      case BruxState.pushDay:
        final cycle = math.sin(t * math.pi * 2);
        return (-0.9 + 0.6 * cycle, -0.7 + 0.7 * cycle);
      case BruxState.pullDay:
        return (-0.35, -0.25);
      case BruxState.legDay:
        final cycle = math.sin(t * math.pi * 2);
        return (-0.35 + 0.08 * cycle, 0.35 - 0.08 * cycle);
      case BruxState.armDay:
        final curl = 0.5 - 0.5 * math.cos(t * math.pi * 2);
        return (-0.35, -0.6 + 1.1 * curl);
      case BruxState.sundayRest:
        return (-0.12, 0.12);
      case BruxState.atRisk:
        final tremor = math.sin(t * math.pi * 18) * 0.08;
        return (-0.45 + tremor, 0.45 - tremor);
      case BruxState.dayComplete:
        return (-1.95, 1.95);
      case BruxState.freezeActive:
        return (-0.1, 0.1);
      case BruxState.streakBroken:
        return (-0.04, 0.04);
      case BruxState.milestone:
        final spin = t * math.pi * 4;
        return (-1.7 + spin, 1.7 - spin);
      default:
        return (-0.35, 0.35);
    }
  }

  void _drawLegs(Canvas canvas, Size size, BruxState state, double animValue) {
    final squat = state == BruxState.legDay
        ? (0.5 - 0.5 * math.cos(animValue * math.pi * 2))
        : 0.0;

    final legHeight = size.height * (0.19 - 0.07 * squat);

    final leftRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(-size.width * 0.09, size.height * 0.24),
        width: size.width * 0.12,
        height: legHeight,
      ),
      const Radius.circular(14),
    );

    final rightRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width * 0.09, size.height * 0.24),
        width: size.width * 0.12,
        height: legHeight,
      ),
      const Radius.circular(14),
    );

    final furPaint = Paint()..color = AppColors.bruxFur;
    final outline = Paint()
      ..color = AppColors.bruxOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(leftRect, furPaint);
    canvas.drawRRect(rightRect, furPaint);
    canvas.drawRRect(leftRect, outline);
    canvas.drawRRect(rightRect, outline);
  }

  void _drawFace(Canvas canvas, Size size, double animValue) {
    final eyePaint = Paint()..color = AppColors.bruxEye;

    final eyeYOffset = state == BruxState.atRisk ? -2.5 : 0.0;
    final eyeScale = state == BruxState.atRisk ? 1.5 : 1.0;

    canvas.drawCircle(
      Offset(-size.width * 0.05, -size.height * 0.25 + eyeYOffset),
      size.width * 0.014 * eyeScale,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.05, -size.height * 0.25 + eyeYOffset),
      size.width * 0.014 * eyeScale,
      eyePaint,
    );

    final noseRect = Rect.fromCenter(
      center: Offset(0, -size.height * 0.20),
      width: size.width * 0.07,
      height: size.height * 0.038,
    );
    final nosePaint = Paint()..color = AppColors.bruxNose;
    canvas.drawOval(noseRect, nosePaint);

    final mouth = Path();
    if (state == BruxState.streakBroken) {
      mouth
        ..moveTo(-size.width * 0.03, -size.height * 0.165)
        ..lineTo(size.width * 0.03, -size.height * 0.165);
    } else {
      mouth.addArc(
        Rect.fromCenter(
          center: Offset(0, -size.height * 0.17),
          width: size.width * 0.08,
          height: size.height * 0.04,
        ),
        0,
        math.pi,
      );
    }

    final mouthPaint = Paint()
      ..color = AppColors.bruxOutline
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(mouth, mouthPaint);
  }

  void _drawShirt(Canvas canvas, Size size, double animValue) {
    final shirt = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, size.height * 0.03),
            width: size.width * 0.34,
            height: size.height * 0.28,
          ),
          Radius.circular(size.width * 0.09),
        ),
      );

    final shirtPaint = Paint()..color = AppColors.bruxShirt;
    final outline = Paint()
      ..color = AppColors.bruxOutline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawPath(shirt, shirtPaint);
    canvas.drawPath(shirt, outline);
  }

  void _drawTattoos(Canvas canvas, Size size, double animValue) {
    final tattooPaint = Paint()
      ..color = AppColors.bruxTattoo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final leftTattoo = Path()
      ..moveTo(-size.width * 0.26, -size.height * 0.05)
      ..lineTo(-size.width * 0.22, 0)
      ..lineTo(-size.width * 0.26, size.height * 0.05);

    final rightTattoo = Path()
      ..moveTo(size.width * 0.26, -size.height * 0.05)
      ..lineTo(size.width * 0.22, 0)
      ..lineTo(size.width * 0.26, size.height * 0.05);

    canvas.drawPath(leftTattoo, tattooPaint);
    canvas.drawPath(rightTattoo, tattooPaint);
  }

  void _drawIceBlock(Canvas canvas, Size size, double animValue) {
    final shimmer = 0.1 + (0.1 * math.sin(animValue * math.pi * 2));
    final icePaint = Paint()
      ..color = AppColors.freeze.withValues(alpha: 0.28 + shimmer)
      ..style = PaintingStyle.fill;

    final iceOutline = Paint()
      ..color = AppColors.freeze
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, size.height * 0.08),
        width: size.width * 0.66,
        height: size.height * 0.55,
      ),
      Radius.circular(size.width * 0.08),
    );

    canvas.drawRRect(rect, icePaint);
    canvas.drawRRect(rect, iceOutline);
  }

  void _drawPulseGlow(Canvas canvas, Size size, double t) {
    final pulse = 0.1 + 0.1 * math.sin(t * math.pi * 2);
    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.14 + pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    canvas.drawCircle(Offset.zero, size.width * 0.30, glowPaint);
  }

  void _drawCouch(Canvas canvas, Size size) {
    final couchPaint = Paint()
      ..color = AppColors.textMuted.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    final couch = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(0, size.height * 0.33),
        width: size.width * 0.65,
        height: size.height * 0.12,
      ),
      const Radius.circular(14),
    );

    canvas.drawRRect(couch, couchPaint);
  }

  @override
  bool shouldRepaint(covariant BruxPainter oldDelegate) {
    return oldDelegate.state != state || oldDelegate.animValue != animValue;
  }
}
