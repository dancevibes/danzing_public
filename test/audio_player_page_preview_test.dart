import 'package:dan_z_i_n_g/files_feature/audio_player_page/audio_player_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AudioPlayerPageWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      AudioPlayerPageWidget(
        routineRef: PreviewDocumentReference(),
        audioURL: 'https://example.com/preview.mp3',
        audioName: 'Preview Dance Event',
        fileRef: PreviewDocumentReference(),
      ),
    );

    expect(find.byType(AudioPlayerPageWidget), findsOneWidget);
  });
}
