// lib/features/home/widgets/streak_card.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';
import '../../../shared/widgets/brux/brux_widget.dart';

class StreakCard extends StatefulWidget {
  const StreakCard({
    super.key,
    required this.streak,
    required this.bruxState,
  });

  final int streak;
  final BruxState bruxState;

  @override
  State<StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<StreakCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (widget.streak > 0) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant StreakCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.streak > 0 && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (widget.streak == 0 && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.streak > 0 ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.15),
              AppColors.surface,
            ],
          ),
          borderRadius: AppSpacing.borderRadiusXL,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryShadow,
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // BRUX mascot
            BruxWidget(
              state: widget.bruxState,
              size: 100,
            ),

            AppSpacing.gapH24,

            // Streak info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT STREAK',
                    style: AppTypography.label.copyWith(
                      color: AppColors.textMuted,
                      letterSpacing: 2,
                    ),
                  ),
                  AppSpacing.gapV4,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColors.streakGradient.createShader(bounds),
                        child: Text(
                          '${widget.streak}',
                          style: AppTypography.streakNumber.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12, left: 8),
                        child: Text(
                          widget.streak == 1 ? 'DAY' : 'DAYS',
                          style: AppTypography.displaySmall.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapV8,
                  // Fire emoji row based on streak
                  Row(
                    children: List.generate(
                      (widget.streak ~/ 5).clamp(1, 7),
                      (index) => Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Text(
                          '🔥',
                          style: AppTextStyles.sessionName.copyWith(
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
