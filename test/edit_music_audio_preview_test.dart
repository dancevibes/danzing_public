import 'package:dan_z_i_n_g/files_feature/edit_music_audio/edit_music_audio_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EditMusicAudioWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      EditMusicAudioWidget(
        musicName: 'Preview Dance Event',
        musicPath: 'https://example.com/preview.mp3',
        routineRef: PreviewDocumentReference(),
      ),
    );

    expect(find.byType(EditMusicAudioWidget), findsOneWidget);
  });
}
