// lib/features/progress/screens/photos_tab.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:grindos/features/progress/providers/progress_provider.dart';
import 'package:grindos/features/progress/widgets/photo_upload_button.dart';
import 'package:grindos/shared/widgets/brux/brux_widget.dart';

class PhotosTab extends StatelessWidget {
  const PhotosTab({
    super.key,
    required this.photos,
    required this.userId,
    required this.onUploadCompleted,
  });

  final List<ProgressPhotoItem> photos;
  final String userId;
  final ValueChanged<List<ProgressPhotoItem>> onUploadCompleted;

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 24),
          const Center(child: BruxWidget(state: BruxState.idle, size: 180)),
          const SizedBox(height: 16),
          Text(
            'Take your first progress photo',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyText.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          PhotoUploadButton(userId: userId, onPhotosChanged: onUploadCompleted),
        ],
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: PhotoUploadButton(
            userId: userId,
            onPhotosChanged: onUploadCompleted,
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: photos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final photo = photos[index];
              return GestureDetector(
                onTap: () => _openFullScreen(context, photo),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        photo.storagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: AppColors.surface,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.broken_image,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          color: AppColors.background.withValues(alpha: 0.67),
                          child: Text(
                            '${photo.date.year}-${photo.date.month.toString().padLeft(2, '0')}-${photo.date.day.toString().padLeft(2, '0')}',
                            style: AppTextStyles.labelText.copyWith(
                              color: AppColors.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _openFullScreen(
    BuildContext context,
    ProgressPhotoItem photo,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.background,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InteractiveViewer(
              child: Image.network(photo.storagePath, fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '${photo.date.year}-${photo.date.month.toString().padLeft(2, '0')}-${photo.date.day.toString().padLeft(2, '0')}',
                style: AppTextStyles.labelText.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
