import 'package:dan_z_i_n_g/backend/media_download/media_download_types.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildMediaDownloadFileName', () {
    test('preserves the original file extension from a Firebase URL', () {
      expect(
        buildMediaDownloadFileName(
          requestedName: 'Practice routine',
          sourceUrl:
              'https://firebasestorage.googleapis.com/v0/b/example/o/routines%2Fpractice.mov?alt=media&token=abc',
          kind: MediaDownloadKind.video,
        ),
        'Practice routine.mov',
      );
    });

    test('does not treat a decimal in the title as a file extension', () {
      expect(
        buildMediaDownloadFileName(
          requestedName: 'Dance 2.0',
          sourceUrl: 'https://example.com/dance.mp4',
          kind: MediaDownloadKind.video,
        ),
        'Dance 2.0.mp4',
      );
    });

    test(
      'uses the original extension when a title has a different extension',
      () {
        expect(
          buildMediaDownloadFileName(
            requestedName: 'Voice note.mp3',
            sourceUrl: 'https://example.com/voice-note.m4a',
            kind: MediaDownloadKind.audio,
          ),
          'Voice note.m4a',
        );
      },
    );

    test('sanitizes file names and keeps a supplied extension', () {
      expect(
        buildMediaDownloadFileName(
          requestedName: r'../voice:note.mp3',
          sourceUrl: 'https://example.com/audio.mp3',
          kind: MediaDownloadKind.audio,
        ),
        '.._voice_note.mp3',
      );
    });

    test('uses a safe media-specific extension when none is available', () {
      expect(
        buildMediaDownloadFileName(
          requestedName: '',
          sourceUrl: 'https://example.com/',
          kind: MediaDownloadKind.audio,
        ),
        'danZING audio.m4a',
      );
    });
  });
}
