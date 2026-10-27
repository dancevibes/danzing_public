import 'package:dan_z_i_n_g/files_feature/upload_recording/upload_recording_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview UploadRecordingWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      UploadRecordingWidget(
        routineRef: PreviewDocumentReference(),
        uploadSource: 'Preview content',
      ),
    );

    expect(find.byType(UploadRecordingWidget), findsOneWidget);
  });
}
