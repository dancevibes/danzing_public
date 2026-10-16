import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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
  final temporaryDirectory = await getTemporaryDirectory();
  final uniqueDirectory = Directory(
    p.join(
      temporaryDirectory.path,
      'danzing_downloads',
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}',
    ),
  );
  await uniqueDirectory.create(recursive: true);
  final mediaFile = File(p.join(uniqueDirectory.path, resolvedName));

  try {
    final uri = Uri.tryParse(sourceUrl);
    try {
      if (uri?.scheme == 'file') {
        await File.fromUri(uri!).openRead().pipe(mediaFile.openWrite());
      } else if (_isFirebaseStorageUrl(uri)) {
        await _downloadFirebaseFile(
          FirebaseStorage.instance.refFromURL(sourceUrl),
          mediaFile,
          onProgress,
        );
      } else {
        await _downloadHttpFile(sourceUrl, mediaFile, onProgress);
      }
    } on SocketException {
      throw const MediaDownloadNetworkException();
    } on TimeoutException {
      throw const MediaDownloadNetworkException();
    }

    if (!await mediaFile.exists() || await mediaFile.length() == 0) {
      throw const FileSystemException('The downloaded media file is empty.');
    }

    String? savedLocation;
    if (Platform.isAndroid || Platform.isIOS) {
      savedLocation = await FlutterFileDialog.saveFile(
        params: SaveFileDialogParams(sourceFilePath: mediaFile.path),
      );
    } else {
      savedLocation = await FilePicker.platform.saveFile(
        dialogTitle: 'Save media',
        fileName: resolvedName,
        bytes: await mediaFile.readAsBytes(),
      );
    }

    if (savedLocation == null) return null;

    return MediaDownloadResult(fileName: resolvedName, location: savedLocation);
  } finally {
    if (await uniqueDirectory.exists()) {
      await uniqueDirectory.delete(recursive: true);
    }
  }
}

bool _isFirebaseStorageUrl(Uri? uri) {
  if (uri == null) return false;
  if (uri.scheme == 'gs') return true;
  return uri.host == 'firebasestorage.googleapis.com' ||
      uri.host == 'firebasestorage.app' ||
      (uri.pathSegments.contains('b') && uri.pathSegments.contains('o'));
}

Future<void> _downloadFirebaseFile(
  Reference reference,
  File destination,
  MediaDownloadProgressCallback? onProgress,
) async {
  final task = reference.writeToFile(destination);
  Object? streamError;
  StackTrace? streamStackTrace;
  final subscription = task.snapshotEvents.listen(
    (snapshot) {
      final totalBytes = snapshot.totalBytes;
      if (totalBytes > 0) {
        onProgress?.call(snapshot.bytesTransferred / totalBytes);
      }
    },
    onError: (Object error, StackTrace stackTrace) {
      streamError = error;
      streamStackTrace = stackTrace;
    },
  );
  try {
    await task;
    if (streamError != null) {
      Error.throwWithStackTrace(streamError!, streamStackTrace!);
    }
    onProgress?.call(1);
  } finally {
    await subscription.cancel();
  }
}

Future<void> _downloadHttpFile(
  String sourceUrl,
  File destination,
  MediaDownloadProgressCallback? onProgress,
) async {
  final uri = Uri.tryParse(sourceUrl);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    throw ArgumentError.value(sourceUrl, 'sourceUrl', 'Unsupported media URL.');
  }

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 25);
  try {
    final request = await client.getUrl(uri);
    final response = await request.close().timeout(const Duration(seconds: 45));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Media download failed with HTTP ${response.statusCode}.',
        uri: uri,
      );
    }

    final totalBytes = response.contentLength;
    var receivedBytes = 0;
    final output = destination.openWrite();
    try {
      await for (final chunk in response.timeout(const Duration(minutes: 2))) {
        output.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          onProgress?.call(receivedBytes / totalBytes);
        }
      }
      await output.flush();
    } finally {
      await output.close();
    }
    if (totalBytes >= 0 && receivedBytes != totalBytes) {
      throw const FileSystemException('The media download was incomplete.');
    }
    onProgress?.call(1);
  } finally {
    client.close(force: true);
  }
}
