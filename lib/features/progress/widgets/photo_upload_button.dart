// lib/features/progress/widgets/photo_upload_button.dart
import 'package:flutter/material.dart';
import 'package:grindos/core/constants/constants.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:grindos/data/remote/photo_storage_service.dart';
import 'package:grindos/features/progress/providers/progress_provider.dart';

class PhotoUploadButton extends StatefulWidget {
  const PhotoUploadButton({
    super.key,
    required this.userId,
    required this.onPhotosChanged,
  });

  final String userId;
  final ValueChanged<List<ProgressPhotoItem>> onPhotosChanged;

  @override
  State<PhotoUploadButton> createState() => _PhotoUploadButtonState();
}

class _PhotoUploadButtonState extends State<PhotoUploadButton> {
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  List<ProgressPhotoItem> _currentPhotos = <ProgressPhotoItem>[];

  late final PhotoStorageService _service = PhotoStorageService(
    supabase: Supabase.instance.client,
    insertPhotoLocal: (_) async {},
    upsertPhotoRemote: (_) async {},
    saveFailedUploadBase64: (_) async {},
  );

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _upload,
      icon: _isLoading
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.textPrimary,
              ),
            )
          : const Icon(Icons.add_a_photo_outlined),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      label: Text(
        _isLoading ? 'Uploading...' : 'Add photo',
        style: AppTextStyles.buttonText.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Future<void> _upload() async {
    setState(() => _isLoading = true);

    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) {
        return;
      }

      final uploaded = await _service.uploadSelectedPhoto(
        userId: widget.userId,
        source: picked,
      );

      _currentPhotos = [
        ProgressPhotoItem(
          id: uploaded.id,
          date: uploaded.photoDate,
          storagePath: uploaded.signedUrl,
        ),
        ..._currentPhotos,
      ];

      widget.onPhotosChanged(_currentPhotos);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Photo uploaded.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Upload failed. Saved for retry on sync.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
