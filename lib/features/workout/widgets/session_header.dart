// lib/features/workout/widgets/session_header.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';

class SessionHeader extends StatelessWidget {
  const SessionHeader({
    super.key,
    required this.sessionTitle,
    required this.subtitle,
  });

  final String sessionTitle;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.2),
            Colors.transparent,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.elevated),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sessionTitle,
            style: AppTextStyles.sessionName.copyWith(
              fontSize: 32,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTextStyles.bodySmall.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
