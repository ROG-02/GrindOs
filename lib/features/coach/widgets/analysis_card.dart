// lib/features/coach/widgets/analysis_card.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';

class AnalysisCard extends StatelessWidget {
  const AnalysisCard({
    super.key,
    required this.analysis,
    required this.lastUpdatedLabel,
    required this.errorMessage,
  });

  final String? analysis;
  final String? lastUpdatedLabel;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.elevated),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COACH ANALYSIS',
            style: AppTextStyles.sessionName.copyWith(
              fontSize: 24,
            ),
          ),
          if (lastUpdatedLabel != null) ...[
            const SizedBox(height: 6),
            Text(
              lastUpdatedLabel!,
              style: AppTextStyles.labelText.copyWith(
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            analysis ?? 'Request analysis to get weekly coaching insights.',
            style: AppTextStyles.bodyText.copyWith(
              fontSize: 15,
              height: 1.45,
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              errorMessage!,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
