// lib/features/settings/widgets/settings_section.dart
import 'package:flutter/material.dart';
import '../../../core/constants/constants.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.label.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.5,
          ),
        ),
        AppSpacing.gapV8,
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppSpacing.borderRadiusMD,
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  Divider(
                    height: 1,
                    color: AppColors.border.withValues(alpha: 0.5),
                    indent: 56,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
