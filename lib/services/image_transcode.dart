import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Transcodes an image FILE to WebP (Android) / JPEG (iOS), resized.
/// Returns (bytes, filename) for MultipartFile.fromBytes. Never throws:
/// falls back to the original file bytes + name.
class ImageTranscode {
  const ImageTranscode._();
  static const int maxEdge = 1600;
  static const int quality = 80;

  static Future<({Uint8List bytes, String filename})> fileForUpload(File file) async {
    final name = file.uri.pathSegments.isNotEmpty ? file.uri.pathSegments.last : 'upload.jpg';
    try {
      final toWebp = Platform.isAndroid;
      final out = await FlutterImageCompress.compressWithFile(
        file.path, minWidth: maxEdge, minHeight: maxEdge, quality: quality,
        format: toWebp ? CompressFormat.webp : CompressFormat.jpeg,
      );
      if (out == null || out.isEmpty) {
        return (bytes: await file.readAsBytes(), filename: name);
      }
      return (bytes: out, filename: _ext(name, toWebp ? 'webp' : 'jpg'));
    } catch (_) {
      return (bytes: await file.readAsBytes(), filename: name);
    }
  }

  static String _ext(String f, String ext) {
    final dot = f.lastIndexOf('.');
    return (dot <= 0 ? f : f.substring(0, dot)) + '.' + ext;
  }
}
