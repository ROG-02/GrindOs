// lib/features/settings/widgets/profile_header.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.level,
    required this.totalXp,
    required this.memberSince,
  });

  final String name;
  final int level;
  final int totalXp;
  final String memberSince;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.xp.withValues(alpha: 0.2),
            AppColors.surface,
          ],
        ),
        borderRadius: AppSpacing.borderRadiusXL,
        border: Border.all(
          color: AppColors.xp.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppColors.xpGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.xpShadow,
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: AppTypography.sessionTitle.copyWith(
                  color: Colors.white,
                  fontSize: 36,
                ),
              ),
            ),
          ),

          AppSpacing.gapH16,

          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTypography.cardTitle.copyWith(fontSize: 22),
                ),
                AppSpacing.gapV4,
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.xpGradient,
                        borderRadius: AppSpacing.borderRadiusFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.shield_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          AppSpacing.gapH4,
                          Text(
                            'Level $level',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppSpacing.gapH8,
                    Text(
                      '$totalXp XP',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.xp,
                      ),
                    ),
                  ],
                ),
                AppSpacing.gapV4,
                Text(
                  'Member since $memberSince',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
