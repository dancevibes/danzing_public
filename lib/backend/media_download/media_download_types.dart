enum MediaDownloadKind { audio, video }

typedef MediaDownloadProgressCallback = void Function(double? progress);

class MediaDownloadResult {
  const MediaDownloadResult({required this.fileName, this.location});

  final String fileName;
  final String? location;
}

class MediaDownloadNetworkException implements Exception {
  const MediaDownloadNetworkException();

  @override
  String toString() => 'The media download failed because of a network error.';
}

class MediaDownloadInProgressException implements Exception {
  const MediaDownloadInProgressException();

  @override
  String toString() => 'This media is already being downloaded.';
}

String buildMediaDownloadFileName({
  required String requestedName,
  required String sourceUrl,
  required MediaDownloadKind kind,
}) {
  final uri = Uri.tryParse(sourceUrl);
  final sourceName = uri == null || uri.pathSegments.isEmpty
      ? ''
      : Uri.decodeComponent(uri.pathSegments.last);
  final sourceExtension = _fileExtension(sourceName);

  var safeName = requestedName.trim().replaceAll(
    RegExp(r'[\\/:*?"<>|\x00-\x1F]'),
    '_',
  );
  safeName = safeName.replaceAll(RegExp(r'[ .]+$'), '');
  if (safeName.isEmpty) {
    safeName = sourceName
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_')
        .replaceAll(RegExp(r'[ .]+$'), '');
  }
  if (safeName.isEmpty) {
    safeName = kind == MediaDownloadKind.video
        ? 'danZING video'
        : 'danZING audio';
  }

  final requestedExtension = _fileExtension(safeName);
  if (sourceExtension.isNotEmpty) {
    if (requestedExtension.toLowerCase() == sourceExtension.toLowerCase()) {
      return safeName;
    }
    if (_mediaExtensions.contains(requestedExtension.toLowerCase())) {
      safeName = safeName.substring(
        0,
        safeName.length - requestedExtension.length,
      );
    }
    return '$safeName$sourceExtension';
  }
  if (_mediaExtensions.contains(requestedExtension.toLowerCase())) {
    return safeName;
  }

  final extension = kind == MediaDownloadKind.video ? '.mp4' : '.m4a';
  return '$safeName$extension';
}

const _mediaExtensions = {
  '.3g2',
  '.3gp',
  '.aac',
  '.aiff',
  '.amr',
  '.avi',
  '.flac',
  '.m4a',
  '.m4v',
  '.mkv',
  '.mov',
  '.mp3',
  '.mp4',
  '.mpeg',
  '.mpg',
  '.ogg',
  '.opus',
  '.wav',
  '.webm',
  '.wma',
};

String _fileExtension(String name) {
  final separator = name.lastIndexOf('.');
  if (separator <= 0 || separator == name.length - 1) return '';
  final extension = name.substring(separator);
  return RegExp(r'^\.[a-zA-Z0-9]{1,10}$').hasMatch(extension) ? extension : '';
}
