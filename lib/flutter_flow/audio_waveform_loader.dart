import 'audio_waveform_loader_stub.dart'
    if (dart.library.io) 'audio_waveform_loader_io.dart' as implementation;

Future<List<double>> loadAudioWaveform(String audioPath) =>
    implementation.loadAudioWaveform(audioPath);
