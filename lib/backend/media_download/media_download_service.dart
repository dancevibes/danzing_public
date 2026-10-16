import 'media_download_types.dart';
import 'media_download_service_stub.dart'
    if (dart.library.io) 'media_download_service_io.dart'
    if (dart.library.js_interop) 'media_download_service_web.dart'
    as platform;

export 'media_download_types.dart';

final Set<String> _activeDownloads = <String>{};

Future<MediaDownloadResult?> saveMediaDownload({
  required String sourceUrl,
  required String fileName,
  required MediaDownloadKind kind,
  MediaDownloadProgressCallback? onProgress,
}) async {
  final source = sourceUrl.trim();
  if (source.isEmpty) {
    throw ArgumentError.value(
      sourceUrl,
      'sourceUrl',
      'A media URL is required.',
    );
  }
  final uri = Uri.tryParse(source);
  final key = uri != null && _isFirebaseStorageUrl(uri)
      ? uri.replace(query: '', fragment: '').toString()
      : source;
  if (!_activeDownloads.add(key)) {
    throw const MediaDownloadInProgressException();
  }

  try {
    return await platform.saveMediaDownload(
      sourceUrl: source,
      fileName: fileName,
      kind: kind,
      onProgress: onProgress,
    );
  } finally {
    _activeDownloads.remove(key);
  }
}

bool _isFirebaseStorageUrl(Uri uri) =>
    uri.scheme == 'gs' ||
    uri.host == 'firebasestorage.googleapis.com' ||
    uri.host == 'firebasestorage.app' ||
    (uri.pathSegments.contains('b') && uri.pathSegments.contains('o'));
