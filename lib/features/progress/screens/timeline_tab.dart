// lib/features/progress/screens/timeline_tab.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/progress/providers/progress_provider.dart';
import 'package:grindos/features/progress/widgets/streak_heatmap.dart';

class TimelineTab extends StatelessWidget {
  const TimelineTab({super.key, required this.state});

  final ProgressState state;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '12-WEEK TRAINING MAP',
          style: AppTextStyles.screenTitle.copyWith(
            fontSize: 26,
          ),
        ),
        const SizedBox(height: 12),
        StreakHeatmap(cells: state.heatmapCells),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'CURRENT',
                value: '${state.currentStreak}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'LONGEST',
                value: '${state.longestStreak}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                label: 'SESSIONS',
                value: '${state.totalSessions}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.elevated),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.sessionName.copyWith(
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.labelText.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
