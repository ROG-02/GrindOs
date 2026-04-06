// lib/features/progress/screens/strength_tab.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/progress/providers/progress_provider.dart';
import 'package:grindos/features/progress/widgets/strength_chart.dart';

class StrengthTab extends StatelessWidget {
  const StrengthTab({
    super.key,
    required this.state,
    required this.onExerciseSelected,
  });

  final ProgressState state;
  final ValueChanged<String> onExerciseSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'STRENGTH PROGRESSION',
          style: AppTextStyles.screenTitle.copyWith(
            fontSize: 26,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.exercises.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final exercise = state.exercises[index];
              final selected = exercise == state.selectedExercise;

              return ChoiceChip(
                label: Text(
                  exercise,
                  style: AppTextStyles.labelText.copyWith(
                    color:
                        selected ? AppColors.background : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: AppColors.elevated.withValues(alpha: 0.6),
                ),
                onSelected: (_) => onExerciseSelected(exercise),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.elevated),
          ),
          child: StrengthChart(series: state.selectedSeries),
        ),
      ],
    );
  }
}
