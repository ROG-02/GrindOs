// lib/features/home/widgets/workout_card.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class WorkoutCard extends StatefulWidget {
  const WorkoutCard({
    super.key,
    required this.sessionType,
    required this.sessionName,
    required this.isComplete,
    required this.onTap,
  });

  final String sessionType;
  final String sessionName;
  final bool isComplete;
  final VoidCallback onTap;

  @override
  State<WorkoutCard> createState() => _WorkoutCardState();
}

class _WorkoutCardState extends State<WorkoutCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.buttonPress,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getSessionColor() {
    if (widget.sessionType.startsWith('upper')) {
      return widget.sessionType.contains('b')
          ? AppColors.upperPull
          : AppColors.upperPush;
    }
    return AppColors.lower;
  }

  IconData _getSessionIcon() {
    if (widget.sessionType == 'rest') return Icons.weekend_rounded;
    if (widget.sessionType.startsWith('upper')) {
      return Icons.fitness_center_rounded;
    }
    return Icons.directions_run_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final sessionColor = _getSessionColor();
    final isRest = widget.sessionType == 'rest';

    return GestureDetector(
      onTapDown: (_) {
        if (!widget.isComplete && !isRest) {
          _controller.forward();
          HapticUtils.light();
        }
      },
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.isComplete || isRest ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: widget.isComplete
                ? AppColors.completeGradient
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      sessionColor.withValues(alpha: 0.2),
                      AppColors.surface,
                    ],
                  ),
            borderRadius: AppSpacing.borderRadiusXL,
            border: Border.all(
              color: widget.isComplete
                  ? AppColors.complete
                  : sessionColor.withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (widget.isComplete ? AppColors.complete : sessionColor)
                    .withValues(alpha: 0.2),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: widget.isComplete
                      ? Colors.white.withValues(alpha: 0.2)
                      : sessionColor.withValues(alpha: 0.2),
                  borderRadius: AppSpacing.borderRadiusMD,
                ),
                child: Icon(
                  widget.isComplete
                      ? Icons.check_circle_rounded
                      : _getSessionIcon(),
                  color: widget.isComplete ? Colors.white : sessionColor,
                  size: 32,
                ),
              ),

              AppSpacing.gapH16,

              // Session info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isComplete ? 'COMPLETED' : "TODAY'S WORKOUT",
                      style: AppTypography.caption.copyWith(
                        color: widget.isComplete
                            ? Colors.white.withValues(alpha: 0.8)
                            : AppColors.textMuted,
                        letterSpacing: 1.5,
                      ),
                    ),
                    AppSpacing.gapV4,
                    Text(
                      widget.sessionName,
                      style: AppTypography.cardTitle.copyWith(
                        color: widget.isComplete
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (!widget.isComplete && !isRest) ...[
                      AppSpacing.gapV8,
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.xp,
                            size: 16,
                          ),
                          AppSpacing.gapH4,
                          Text(
                            '+25 XP',
                            style: AppTypography.label.copyWith(
                              color: AppColors.xp,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Arrow or checkmark
              if (!widget.isComplete && !isRest)
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: sessionColor,
                    borderRadius: AppSpacing.borderRadiusFull,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
