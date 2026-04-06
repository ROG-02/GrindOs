// lib/features/progress/screens/progress_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/progress/providers/progress_provider.dart';
import 'package:grindos/features/progress/screens/photos_tab.dart';
import 'package:grindos/features/progress/screens/strength_tab.dart';
import 'package:grindos/features/progress/screens/timeline_tab.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(progressProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          title: Text(
            'PROGRESS',
            style: AppTypography.screenTitle,
          ),
          bottom: TabBar(
            indicatorColor: AppColors.primary,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textMuted,
            labelStyle: AppTypography.labelBold,
            tabs: const [
              Tab(text: 'Timeline'),
              Tab(text: 'Strength'),
              Tab(text: 'Photos'),
            ],
          ),
        ),
        body: state.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              '$error',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          data: (progressState) {
            return TabBarView(
              children: [
                TimelineTab(state: progressState),
                StrengthTab(
                  state: progressState,
                  onExerciseSelected: (exercise) {
                    ref
                        .read(progressProvider.notifier)
                        .selectExercise(exercise);
                  },
                ),
                PhotosTab(
                  photos: progressState.photos,
                  userId: userId,
                  onUploadCompleted: (photos) {
                    ref.read(progressProvider.notifier).setPhotos(photos);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
