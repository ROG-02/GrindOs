// lib/features/onboarding/widgets/xp_badge.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class XpBadge extends StatelessWidget {
  const XpBadge({
    super.key,
    required this.xp,
    this.showPlus = true,
    this.size = XpBadgeSize.medium,
  });

  final int xp;
  final bool showPlus;
  final XpBadgeSize size;

  @override
  Widget build(BuildContext context) {
    final config = _getConfig();

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: config.horizontalPadding,
        vertical: config.verticalPadding,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.xpGradient,
        borderRadius: AppSpacing.borderRadiusFull,
        boxShadow: [
          BoxShadow(
            color: AppColors.xpShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            color: Colors.white,
            size: config.iconSize,
          ),
          SizedBox(width: config.spacing),
          Text(
            showPlus && xp > 0 ? '+$xp XP' : '$xp XP',
            style: AppTypography.labelBold.copyWith(
              color: Colors.white,
              fontSize: config.fontSize,
            ),
          ),
        ],
      ),
    );
  }

  _BadgeConfig _getConfig() {
    switch (size) {
      case XpBadgeSize.small:
        return const _BadgeConfig(
          horizontalPadding: 10,
          verticalPadding: 6,
          iconSize: 14,
          fontSize: 11,
          spacing: 4,
        );
      case XpBadgeSize.medium:
        return const _BadgeConfig(
          horizontalPadding: 14,
          verticalPadding: 8,
          iconSize: 18,
          fontSize: 13,
          spacing: 6,
        );
      case XpBadgeSize.large:
        return const _BadgeConfig(
          horizontalPadding: 18,
          verticalPadding: 10,
          iconSize: 22,
          fontSize: 16,
          spacing: 8,
        );
    }
  }
}

enum XpBadgeSize { small, medium, large }

class _BadgeConfig {
  const _BadgeConfig({
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.iconSize,
    required this.fontSize,
    required this.spacing,
  });

  final double horizontalPadding;
  final double verticalPadding;
  final double iconSize;
  final double fontSize;
  final double spacing;
}
