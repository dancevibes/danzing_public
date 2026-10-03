import 'dart:io';
import 'dart:math' as math;

import 'package:just_waveform/just_waveform.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<List<double>> loadAudioWaveform(String audioPath) async {
  final cacheDirectory = Directory(
      p.join((await getTemporaryDirectory()).path, 'danzing_waveforms'));
  await cacheDirectory.create(recursive: true);

  final cacheKey = _stableHash(audioPath);
  final waveformFile = File(p.join(cacheDirectory.path, '$cacheKey.wave'));
  if (await waveformFile.exists()) {
    try {
      return _amplitudes(await JustWaveform.parse(waveformFile));
    } on FormatException {
      await waveformFile.delete();
    }
  }

  final audioFile = await _localAudioFile(audioPath, cacheDirectory, cacheKey);
  await JustWaveform.extract(
    audioInFile: audioFile,
    waveOutFile: waveformFile,
    zoom: const WaveformZoom.pixelsPerSecond(20),
  ).firstWhere((progress) => progress.waveform != null);

  return _amplitudes(await JustWaveform.parse(waveformFile));
}

Future<File> _localAudioFile(
  String audioPath,
  Directory cacheDirectory,
  String cacheKey,
) async {
  final uri = Uri.tryParse(audioPath);
  if (uri != null && uri.scheme == 'file') {
    return File.fromUri(uri);
  }
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    final localFile = File(audioPath);
    if (await localFile.exists()) return localFile;
    throw ArgumentError.value(audioPath, 'audioPath', 'Unsupported audio path');
  }

  final extension = p.extension(uri.path);
  final safeExtension = RegExp(r'^\.[a-zA-Z0-9]{1,8}$').hasMatch(extension)
      ? extension
      : '.audio';
  final audioFile =
      File(p.join(cacheDirectory.path, '$cacheKey$safeExtension'));
  if (await audioFile.exists() && await audioFile.length() > 0) {
    return audioFile;
  }

  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    final response = await request.close();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'Audio download failed with HTTP ${response.statusCode}.',
        uri: uri,
      );
    }
    final partialFile = File('${audioFile.path}.part');
    await response.pipe(partialFile.openWrite());
    if (!await partialFile.exists() || await partialFile.length() == 0) {
      throw const FileSystemException('Downloaded audio file is empty.');
    }
    return await partialFile.rename(audioFile.path);
  } finally {
    client.close(force: true);
  }
}

List<double> _amplitudes(Waveform waveform) {
  final pixelCount = waveform.data.length ~/ 2;
  if (pixelCount == 0) {
    throw const FormatException('The audio file has no waveform samples.');
  }
  final sampleLimit = waveform.flags & 1 == 1 ? 127.0 : 32767.0;
  final outputCount = math.min(pixelCount, 360);
  final amplitudes = <double>[];
  for (var outputIndex = 0; outputIndex < outputCount; outputIndex++) {
    final start = outputIndex * pixelCount ~/ outputCount;
    final end = (outputIndex + 1) * pixelCount ~/ outputCount;
    var peak = 0;
    for (var pixel = start; pixel < end; pixel++) {
      final minimum = waveform.data[pixel * 2].abs();
      final maximum = waveform.data[pixel * 2 + 1].abs();
      peak = math.max(peak, math.max(minimum, maximum));
    }
    amplitudes.add((peak / sampleLimit).clamp(0.0, 1.0));
  }
  return amplitudes;
}

String _stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final byte in value.codeUnits) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
