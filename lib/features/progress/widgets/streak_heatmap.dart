// lib/features/progress/widgets/streak_heatmap.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/progress/providers/progress_provider.dart';

class StreakHeatmap extends StatelessWidget {
  const StreakHeatmap({super.key, required this.cells});

  final List<DayHeatmapCell> cells;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: cells.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final cell = cells[index];
        final color = _statusColor(cell.status);
        final label = _statusLabel(cell.status);

        return Tooltip(
          message: '${cell.date.toIso8601String().split('T').first} - $label',
          child: Container(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.elevated),
            ),
            child: cell.status == DayStatus.sunday
                ? Center(
                    child: Text(
                      'R',
                      style: AppTextStyles.labelText.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }

  Color _statusColor(DayStatus status) {
    switch (status) {
      case DayStatus.complete:
        return AppColors.complete;
      case DayStatus.missed:
        return AppColors.danger.withValues(alpha: 0.4);
      case DayStatus.future:
        return AppColors.surface;
      case DayStatus.sunday:
        return AppColors.textMuted;
    }
  }

  String _statusLabel(DayStatus status) {
    switch (status) {
      case DayStatus.complete:
        return 'complete';
      case DayStatus.missed:
        return 'missed';
      case DayStatus.future:
        return 'future';
      case DayStatus.sunday:
        return 'rest';
    }
  }
}
