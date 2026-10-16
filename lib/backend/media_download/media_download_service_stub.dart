import 'media_download_types.dart';

Future<MediaDownloadResult?> saveMediaDownload({
  required String sourceUrl,
  required String fileName,
  required MediaDownloadKind kind,
  MediaDownloadProgressCallback? onProgress,
}) {
  throw UnsupportedError('Media downloads are not supported on this platform.');
}
