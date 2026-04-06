// lib/features/home/widgets/xp_progress_bar.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class XpProgressBar extends StatelessWidget {
  const XpProgressBar({
    super.key,
    required this.currentXp,
    required this.xpForNextLevel,
  });

  final int currentXp;
  final int xpForNextLevel;

  @override
  Widget build(BuildContext context) {
    final progress = xpForNextLevel > 0 ? currentXp / xpForNextLevel : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Progress bar
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: AppColors.elevated,
            borderRadius: AppSpacing.borderRadiusFull,
          ),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: AppDurations.progressBar,
                curve: AppCurves.progressFill,
                decoration: BoxDecoration(
                  gradient: AppColors.xpGradient,
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
                width:
                    (MediaQuery.of(context).size.width - 180) * progress.clamp(0.0, 1.0),
              ),
              // Shimmer effect
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: AppSpacing.borderRadiusFull,
                  child: _ShimmerEffect(progress: progress),
                ),
              ),
            ],
          ),
        ),
        AppSpacing.gapV4,
        // XP text
        Text(
          '$currentXp / $xpForNextLevel XP',
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _ShimmerEffect extends StatefulWidget {
  const _ShimmerEffect({required this.progress});

  final double progress;

  @override
  State<_ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<_ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return FractionallySizedBox(
          widthFactor: widget.progress.clamp(0.0, 1.0),
          alignment: Alignment.centerLeft,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.0 + _controller.value * 2, 0),
                end: Alignment(_controller.value * 2, 0),
                colors: [
                  Colors.transparent,
                  AppColors.whiteShimmer,
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
