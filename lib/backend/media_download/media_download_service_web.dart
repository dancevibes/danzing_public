import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import 'media_download_types.dart';

Future<MediaDownloadResult?> saveMediaDownload({
  required String sourceUrl,
  required String fileName,
  required MediaDownloadKind kind,
  MediaDownloadProgressCallback? onProgress,
}) async {
  final resolvedName = buildMediaDownloadFileName(
    requestedName: fileName,
    sourceUrl: sourceUrl,
    kind: kind,
  );
  final uri = Uri.tryParse(sourceUrl);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    throw ArgumentError.value(sourceUrl, 'sourceUrl', 'Unsupported media URL.');
  }

  final Uint8List bytes;
  if (_isFirebaseStorageUrl(uri)) {
    final data = await FirebaseStorage.instance
        .refFromURL(sourceUrl)
        .getData(1024 * 1024 * 1024);
    if (data == null) {
      throw StateError('The media file is empty or could not be retrieved.');
    }
    bytes = data;
  } else {
    final http.Response response;
    try {
      response = await http.get(uri);
    } on http.ClientException {
      throw const MediaDownloadNetworkException();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Media download failed with HTTP ${response.statusCode}.',
      );
    }
    bytes = response.bodyBytes;
  }
  if (bytes.isEmpty) throw StateError('The downloaded media file is empty.');
  onProgress?.call(1);

  await FilePicker.platform.saveFile(
    fileName: resolvedName,
    bytes: bytes,
    type: FileType.any,
  );
  return MediaDownloadResult(fileName: resolvedName);
}

bool _isFirebaseStorageUrl(Uri uri) =>
    uri.host == 'firebasestorage.googleapis.com' ||
    uri.host == 'firebasestorage.app' ||
    (uri.pathSegments.contains('b') && uri.pathSegments.contains('o'));
