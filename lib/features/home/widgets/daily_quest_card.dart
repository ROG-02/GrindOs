// lib/features/home/widgets/daily_quest_card.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class DailyQuestCard extends StatelessWidget {
  const DailyQuestCard({
    super.key,
    required this.completedTasks,
    required this.totalTasks,
    required this.xpReward,
  });

  final int completedTasks;
  final int totalTasks;
  final int xpReward;

  @override
  Widget build(BuildContext context) {
    final progress = completedTasks / totalTasks;
    final isComplete = completedTasks == totalTasks;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isComplete
            ? AppColors.milestone.withValues(alpha: 0.15)
            : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLG,
        border: Border.all(
          color: isComplete
              ? AppColors.milestone.withValues(alpha: 0.5)
              : AppColors.border.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: isComplete
                      ? AppColors.goldGradient
                      : const LinearGradient(
                          colors: [AppColors.quest, AppColors.quest],
                        ),
                  borderRadius: AppSpacing.borderRadiusSM,
                ),
                child: Icon(
                  isComplete
                      ? Icons.emoji_events_rounded
                      : Icons.flag_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              AppSpacing.gapH12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isComplete ? 'QUEST COMPLETE!' : 'DAILY QUEST',
                      style: AppTypography.label.copyWith(
                        color: isComplete
                            ? AppColors.milestone
                            : AppColors.textMuted,
                        letterSpacing: 1.5,
                      ),
                    ),
                    Text(
                      'Complete all 5 daily tasks',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isComplete
                      ? AppColors.milestone.withValues(alpha: 0.2)
                      : AppColors.xp.withValues(alpha: 0.2),
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: isComplete ? AppColors.milestone : AppColors.xp,
                      size: 16,
                    ),
                    AppSpacing.gapH4,
                    Text(
                      '+$xpReward XP',
                      style: AppTypography.label.copyWith(
                        color: isComplete ? AppColors.milestone : AppColors.xp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapV16,
          // Progress bar
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.elevated,
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
              ),
              AnimatedContainer(
                duration: AppDurations.progressBar,
                curve: AppCurves.progressFill,
                height: 8,
                width: (MediaQuery.of(context).size.width - 64) * progress,
                decoration: BoxDecoration(
                  gradient: isComplete
                      ? AppColors.goldGradient
                      : const LinearGradient(
                          colors: [AppColors.quest, AppColors.primary],
                        ),
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
              ),
            ],
          ),
          AppSpacing.gapV8,
          Text(
            '$completedTasks / $totalTasks tasks',
            style: AppTypography.caption.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
