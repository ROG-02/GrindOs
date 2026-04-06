// lib/features/home/widgets/task_pill.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class TaskPill extends StatefulWidget {
  const TaskPill({
    super.key,
    required this.icon,
    required this.label,
    required this.isComplete,
    required this.xp,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isComplete;
  final int xp;
  final VoidCallback onTap;

  @override
  State<TaskPill> createState() => _TaskPillState();
}

class _TaskPillState extends State<TaskPill>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _checkAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut),
      ),
    );
    _checkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
      ),
    );
  }

  @override
  void didUpdateWidget(covariant TaskPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isComplete != oldWidget.isComplete) {
      if (widget.isComplete) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticUtils.light();
        widget.onTap();
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: AppDurations.fast,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: widget.isComplete
                ? AppColors.complete.withValues(alpha: 0.15)
                : AppColors.surface,
            borderRadius: AppSpacing.borderRadiusFull,
            border: Border.all(
              color: widget.isComplete
                  ? AppColors.complete
                  : AppColors.border.withValues(alpha: 0.5),
              width: widget.isComplete ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated check or icon
              AnimatedSwitcher(
                duration: AppDurations.fast,
                child: widget.isComplete
                    ? ScaleTransition(
                        scale: _checkAnimation,
                        child: const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.complete,
                          size: 20,
                        ),
                      )
                    : Icon(
                        widget.icon,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
              ),
              AppSpacing.gapH8,
              Text(
                widget.label,
                style: AppTypography.bodySmall.copyWith(
                  color: widget.isComplete
                      ? AppColors.complete
                      : AppColors.textPrimary,
                  fontWeight:
                      widget.isComplete ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (!widget.isComplete) ...[
                AppSpacing.gapH8,
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.xp.withValues(alpha: 0.2),
                    borderRadius: AppSpacing.borderRadiusFull,
                  ),
                  child: Text(
                    '+${widget.xp}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.xp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
