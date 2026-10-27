import 'package:dan_z_i_n_g/files_feature/edit_audio_name/edit_audio_name_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EditAudioNameWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      EditAudioNameWidget(
        fileName: 'Preview Dance Event',
        filePath: 'https://example.com/preview.mp3',
        audioUrl: 'https://example.com/preview.mp3',
        filesRef: PreviewDocumentReference(data: {'subFolder': 'Preview'}),
      ),
    );

    expect(find.byType(EditAudioNameWidget), findsOneWidget);
  });
}
