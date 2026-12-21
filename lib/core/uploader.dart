// lib/core/uploader.dart
//
// Uploads files to R2 via a server-side proxy endpoint on koda-server.
// The server receives the raw bytes and puts them to R2 directly,
// avoiding client-side TLS issues with R2's S3 endpoint.
//
// POST /api/v1/uploads
//   Headers: Content-Type: <mime>, X-Upload-Type: avatar|gallery|attachment
//   Body: raw file bytes
//   Response: {cdn_url, max_bytes}

import 'package:flutter/foundation.dart';
import 'api.dart';

class UploadResult {
  final String cdnUrl;
  const UploadResult({required this.cdnUrl});
}

class KodaUploader {
  KodaUploader._();
  static final KodaUploader instance = KodaUploader._();

  /// Uploads [bytes] through the Koda server to R2. Returns the
  /// permanent CDN URL on success. Throws [UploadException] with a
  /// user-readable message on failure.
  ///
  /// Takes raw bytes rather than a File/path -- dart:io's File isn't
  /// available on web at all, and file_picker already hands back
  /// bytes directly cross-platform (`withData: true`), so callers
  /// read bytes from the picker result themselves instead of this
  /// ever touching a filesystem.
  ///
  /// [maxBytes] and [sendTimeout] default to values tuned for small
  /// avatar/attachment uploads -- pass larger ones for upload types with
  /// a bigger server-side limit (e.g. 'digital_product', 100MB, see
  /// Koda.Upload server-side), or the default 8MB/15s will incorrectly
  /// reject or time out an otherwise-valid large file.
  Future<UploadResult> upload({
    required Uint8List bytes,
    required String uploadType,
    required String contentType,
    int maxBytes = 8 * 1024 * 1024,
    Duration? sendTimeout,
  }) async {
    if (bytes.length > maxBytes) {
      final maxMb = (maxBytes / (1024 * 1024)).round();
      throw UploadException('File is too large. Maximum size is ${maxMb}MB.');
    }

    try {
      final cdnUrl = await KodaApi.instance.uploadBytes(
        bytes: bytes,
        uploadType: uploadType,
        contentType: contentType,
        sendTimeout: sendTimeout,
      );

      if (cdnUrl == null) {
        throw const UploadException('Upload failed. Please try again.');
      }

      return UploadResult(cdnUrl: cdnUrl);
    } on UploadException {
      rethrow;
    } catch (e) {
      debugPrint('[KodaUploader] Upload error: $e');
      throw const UploadException('Upload failed. Please check your connection.');
    }
  }
}

class UploadException implements Exception {
  final String message;
  const UploadException(this.message);
  @override
  String toString() => message;
}
