// lib/features/workout/widgets/exercise_card.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/workout/providers/workout_session_provider.dart';
import 'package:grindos/features/workout/widgets/set_row.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.exerciseIndex,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onSetDoneChanged,
  });

  final ExerciseWithSets exercise;
  final int exerciseIndex;
  final void Function(int setIndex, double? value) onWeightChanged;
  final void Function(int setIndex, int? value) onRepsChanged;
  final void Function(int setIndex, bool value) onSetDoneChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.elevated),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.exerciseName,
                  style: AppTextStyles.bodyText.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MetaPill(
                      label:
                          '${exercise.targetSets} sets x ${exercise.targetReps}',
                    ),
                    const SizedBox(width: 8),
                    _MetaPill(label: '${exercise.restSeconds ?? 90}s rest'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.elevated),
          for (var i = 0; i < exercise.sets.length; i++) ...[
            SetRow(
              setNumber: exercise.sets[i].setNumber,
              weightKg: exercise.sets[i].weightKg,
              reps: exercise.sets[i].reps,
              isDone: exercise.sets[i].isDone,
              onWeightChanged: (value) => onWeightChanged(i, value),
              onRepsChanged: (value) => onRepsChanged(i, value),
              onDoneChanged: (value) => onSetDoneChanged(i, value),
            ),
            if (i < exercise.sets.length - 1)
              const Divider(height: 1, color: AppColors.elevated),
          ],
        ],
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelText.copyWith(
          color: AppColors.textPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
