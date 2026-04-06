// lib/features/workout/widgets/set_row.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';

class SetRow extends StatelessWidget {
  const SetRow({
    super.key,
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    required this.isDone,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onDoneChanged,
  });

  final int setNumber;
  final double? weightKg;
  final int? reps;
  final bool isDone;
  final ValueChanged<double?> onWeightChanged;
  final ValueChanged<int?> onRepsChanged;
  final ValueChanged<bool> onDoneChanged;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: isDone
          ? AppColors.complete.withValues(alpha: 0.1)
          : AppColors.surface,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              'SET $setNumber',
              style: AppTextStyles.labelText.copyWith(
                color: isDone ? AppColors.complete : AppColors.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _NumberInput(
              label: 'KG',
              value: weightKg?.toString(),
              enabledColor: isDone ? AppColors.complete : AppColors.textPrimary,
              onChanged: (value) => onWeightChanged(double.tryParse(value)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _NumberInput(
              label: 'REPS',
              value: reps?.toString(),
              enabledColor: isDone ? AppColors.complete : AppColors.textPrimary,
              onChanged: (value) => onRepsChanged(int.tryParse(value)),
            ),
          ),
          const SizedBox(width: 8),
          AnimatedScale(
            duration: const Duration(milliseconds: 180),
            scale: isDone ? 1.08 : 1,
            child: Checkbox(
              value: isDone,
              activeColor: AppColors.complete,
              side:
                  BorderSide(color: AppColors.textMuted.withValues(alpha: 0.7)),
              onChanged: (value) => onDoneChanged(value ?? false),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberInput extends StatelessWidget {
  const _NumberInput({
    required this.label,
    required this.value,
    required this.enabledColor,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final Color enabledColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      style: AppTextStyles.bodyText.copyWith(
        color: enabledColor,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        labelStyle: AppTextStyles.labelText.copyWith(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: AppColors.textPrimary.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
