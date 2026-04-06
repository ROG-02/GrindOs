// lib/features/workout/screens/workout_session_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/workout/providers/workout_session_provider.dart';
import 'package:grindos/features/workout/widgets/exercise_card.dart';
import 'package:grindos/features/workout/widgets/session_header.dart';
import 'package:grindos/shared/widgets/brux/brux_widget.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  const WorkoutSessionScreen({super.key, required this.userId});

  static const String routePath = '/workout/session';
  final String userId;

  @override
  ConsumerState<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  bool _dialogShown = false;

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(workoutSessionProvider);

    ref.listen<AsyncValue<WorkoutSessionState>>(workoutSessionProvider, (
      _,
      next,
    ) {
      final value = next.value;
      if (value == null || !value.isComplete || _dialogShown) {
        return;
      }
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showCompletionModal(context, value);
      });
    });

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldExit = await _confirmExit(context);
          if (shouldExit && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: IconButton(
            onPressed: () async {
              final shouldExit = await _confirmExit(context);
              if (shouldExit && context.mounted) {
                Navigator.of(context).pop();
              }
            },
            icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
          title: Text(
            'WORKOUT SESSION',
            style: AppTypography.screenTitle,
          ),
        ),
        body: sessionState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              'Failed to load workout session.\n$error',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
          ),
          data: (session) {
            return SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        SessionHeader(
                          sessionTitle: session.sessionDisplayName,
                          subtitle:
                              'Log every set. Streak only moves when workout is complete.',
                        ),
                        const SizedBox(height: 16),
                        for (var i = 0; i < session.exercises.length; i++) ...[
                          ExerciseCard(
                            exercise: session.exercises[i],
                            exerciseIndex: i,
                            onWeightChanged: (setIndex, value) {
                              ref
                                  .read(workoutSessionProvider.notifier)
                                  .updateSetWeight(
                                    exerciseIndex: i,
                                    setIndex: setIndex,
                                    value: value,
                                  );
                            },
                            onRepsChanged: (setIndex, value) {
                              ref
                                  .read(workoutSessionProvider.notifier)
                                  .updateSetReps(
                                    exerciseIndex: i,
                                    setIndex: setIndex,
                                    value: value,
                                  );
                            },
                            onSetDoneChanged: (setIndex, value) {
                              ref
                                  .read(workoutSessionProvider.notifier)
                                  .toggleSetDone(
                                    exerciseIndex: i,
                                    setIndex: setIndex,
                                  );
                            },
                          ),
                          const SizedBox(height: 16),
                        ],
                        const SizedBox(height: 96),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      border: Border(
                        top: BorderSide(color: AppColors.borderFaded),
                      ),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: session.hasAnyCompletedSet
                            ? () async {
                                await ref
                                    .read(workoutSessionProvider.notifier)
                                    .finishSession(userId: widget.userId);
                                if (!context.mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Session saved. Keep the streak alive.',
                                    ),
                                  ),
                                );
                                context.go('/home');
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.textMuted,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'FINISH SESSION',
                          style: AppTypography.buttonLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<bool> _confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Leave workout?',
          style: AppTypography.cardTitle,
        ),
        content: Text(
          'Progress will be saved.',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Stay',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.complete,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Leave',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );

    return shouldExit ?? false;
  }

  Future<void> _showCompletionModal(
    BuildContext context,
    WorkoutSessionState session,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                height: 140,
                child: Center(
                  child: BruxWidget(state: BruxState.dayComplete, size: 120),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'SESSION COMPLETE',
                style: AppTypography.screenTitle,
              ),
              const SizedBox(height: 8),
              Text(
                'Workout logged. This contributes to your streak for today.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await ref
                        .read(workoutSessionProvider.notifier)
                        .finishSession(userId: widget.userId);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      context.go('/home');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    'CONFIRM',
                    style: AppTypography.buttonLarge,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    _dialogShown = false;
  }
}
