import 'package:dan_z_i_n_g/files_feature/upload_audio/upload_audio_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview UploadAudioWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      UploadAudioWidget(
        routineRef: PreviewDocumentReference(
          data: {
            'title': 'Preview Dance Event',
            'routineName': 'Preview Routine',
            'display_name': 'Preview Routine',
          },
        ),
      ),
    );

    expect(find.byType(UploadAudioWidget), findsOneWidget);
  });
}
