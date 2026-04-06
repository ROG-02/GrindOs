// lib/data/remote/photo_storage_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class PhotoUploadResult {
  const PhotoUploadResult({
    required this.id,
    required this.photoDate,
    required this.storagePath,
    required this.signedUrl,
  });

  final String id;
  final DateTime photoDate;
  final String storagePath;
  final String signedUrl;
}

class PhotoStorageService {
  PhotoStorageService({
    required SupabaseClient supabase,
    required Future<void> Function(Map<String, dynamic> row) insertPhotoLocal,
    required Future<void> Function(Map<String, dynamic> row) upsertPhotoRemote,
    required Future<void> Function(Map<String, dynamic> fallback)
    saveFailedUploadBase64,
  }) : _supabase = supabase,
       _insertPhotoLocal = insertPhotoLocal,
       _upsertPhotoRemote = upsertPhotoRemote,
       _saveFailedUploadBase64 = saveFailedUploadBase64;

  static const String bucket = 'progress-photos';

  final SupabaseClient _supabase;
  final Future<void> Function(Map<String, dynamic> row) _insertPhotoLocal;
  final Future<void> Function(Map<String, dynamic> row) _upsertPhotoRemote;
  final Future<void> Function(Map<String, dynamic> fallback)
  _saveFailedUploadBase64;
  final Uuid _uuid = const Uuid();

  Future<PhotoUploadResult> uploadSelectedPhoto({
    required String userId,
    required XFile source,
  }) async {
    final sourceBytes = await source.readAsBytes();
    final compressed = await _compressForUpload(sourceBytes);

    final now = DateTime.now();
    final dateLabel =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final id = _uuid.v4();
    final path = '$userId/progress/${dateLabel}_${_uuid.v4()}.jpg';

    try {
      await _supabase.storage
          .from(bucket)
          .uploadBinary(
            path,
            compressed,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final signedUrl = await _supabase.storage
          .from(bucket)
          .createSignedUrl(path, 31536000);

      final row = <String, dynamic>{
        'id': id,
        'user_id': userId,
        'photo_date': DateTime(now.year, now.month, now.day).toIso8601String(),
        'storage_path': signedUrl,
        'updated_at': now.toIso8601String(),
      };

      await _insertPhotoLocal(row);
      await _upsertPhotoRemote(row);

      return PhotoUploadResult(
        id: id,
        photoDate: now,
        storagePath: path,
        signedUrl: signedUrl,
      );
    } catch (_) {
      await _saveFailedUploadBase64(<String, dynamic>{
        'id': id,
        'user_id': userId,
        'photo_date': now.toIso8601String(),
        'storage_path': path,
        'payload_base64': base64Encode(compressed),
        'created_at': now.toIso8601String(),
      });
      rethrow;
    }
  }

  Future<Uint8List> _compressForUpload(Uint8List sourceBytes) async {
    final codec = await ui.instantiateImageCodec(sourceBytes);
    final frame = await codec.getNextFrame();
    final image = frame.image;

    if (image.width <= 1080) {
      return sourceBytes;
    }

    final resizedCodec = await ui.instantiateImageCodec(
      sourceBytes,
      targetWidth: 1080,
    );
    final resizedFrame = await resizedCodec.getNextFrame();
    final resizedImage = resizedFrame.image;
    final data = await resizedImage.toByteData(format: ui.ImageByteFormat.png);

    if (data == null) {
      return sourceBytes;
    }

    // Uses PNG byte output due pure Flutter runtime constraints; upload still uses jpg extension.
    return data.buffer.asUint8List();
  }
}
