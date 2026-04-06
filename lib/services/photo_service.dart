// Drift migration note (not auto-applied):
// ALTER TABLE progress_photos RENAME COLUMN storage_path TO s3_key;
// Current local schema stores object key in progress_photos.storage_path.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:grindos/core/constants/api_endpoints.dart';
import 'package:grindos/data/local/app_database.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

class PhotoService {
  PhotoService({
    required AppDatabase database,
    http.Client? httpClient,
  })  : _database = database,
        _httpClient = httpClient ?? http.Client();

  final AppDatabase _database;
  final http.Client _httpClient;
  final Uuid _uuid = const Uuid();

  final Map<String, _CachedGetUrl> _getUrlCache = <String, _CachedGetUrl>{};

  Future<void> dispose() async {
    _httpClient.close();
  }

  Future<String> uploadPhoto({
    required String userId,
    required XFile source,
  }) async {
    final originalBytes = await source.readAsBytes();
    final compressed = _compressToJpeg(originalBytes);
    final filename = _fileNameFromPath(source.path);

    final putSigned = await _requestPresignedUrl(
      userId: userId,
      filename: filename,
      operation: 'PUT',
    );

    final putResponse = await _httpClient.put(
      Uri.parse(putSigned.url),
      headers: const <String, String>{
        'Content-Type': 'image/jpeg',
      },
      body: compressed,
    );

    if (putResponse.statusCode < 200 || putResponse.statusCode >= 300) {
      throw Exception('S3 upload failed with status ${putResponse.statusCode}');
    }

    final now = DateTime.now();
    await _database.insertProgressPhoto(
      ProgressPhotosCompanion.insert(
        id: _uuid.v4(),
        userId: userId,
        photoDate: DateTime(now.year, now.month, now.day),
        storagePath: putSigned.key,
      ),
    );

    return putSigned.key;
  }

  Future<String?> getDisplayUrl({
    required String userId,
    required String s3Key,
  }) async {
    final cached = _getUrlCache[s3Key];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.url;
    }

    try {
      final signed = await _requestPresignedUrl(
        userId: userId,
        filename: s3Key,
        operation: 'GET',
      );

      final expiresAt = DateTime.now().add(const Duration(hours: 1));
      _getUrlCache[s3Key] = _CachedGetUrl(
        url: signed.url,
        expiresAt: expiresAt,
      );

      return signed.url;
    } catch (_) {
      // Offline fallback: return stale in-memory URL if it exists.
      if (cached != null) {
        return cached.url;
      }
      return null;
    }
  }

  Future<String?> getDisplayUrlForPhotoRecord({
    required String userId,
    required ProgressPhoto photo,
  }) {
    return getDisplayUrl(userId: userId, s3Key: photo.storagePath);
  }

  Uint8List _compressToJpeg(Uint8List source) {
    final decoded = img.decodeImage(source);
    if (decoded == null) {
      return source;
    }

    final resized = decoded.width > 1080
        ? img.copyResize(
            decoded,
            width: 1080,
            interpolation: img.Interpolation.average,
          )
        : decoded;

    return Uint8List.fromList(
      img.encodeJpg(resized, quality: 80),
    );
  }

  String _fileNameFromPath(String path) {
    final normalized = path.replaceAll('\\', '/');
    final segments = normalized.split('/');
    if (segments.isEmpty) {
      return '${_uuid.v4()}.jpg';
    }

    final fileName = segments.last.trim();
    if (fileName.isEmpty) {
      return '${_uuid.v4()}.jpg';
    }

    return fileName;
  }

  Future<_PresignedResult> _requestPresignedUrl({
    required String userId,
    required String filename,
    required String operation,
  }) async {
    final uri = Uri.parse(ApiEndpoints.presignedUrlLambda);

    final response = await _httpClient.post(
      uri,
      headers: const <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, dynamic>{
        'userId': userId,
        'filename': filename,
        'operation': operation,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
          'Presigned URL request failed with status ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid presigned response payload');
    }

    final url = data['url'];
    final key = data['key'];

    if (url is! String || key is! String) {
      throw Exception('Presigned response is missing url or key');
    }

    return _PresignedResult(url: url, key: key);
  }
}

class _PresignedResult {
  const _PresignedResult({required this.url, required this.key});

  final String url;
  final String key;
}

class _CachedGetUrl {
  const _CachedGetUrl({
    required this.url,
    required this.expiresAt,
  });

  final String url;
  final DateTime expiresAt;
}
