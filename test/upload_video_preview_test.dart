import 'package:dan_z_i_n_g/files_feature/upload_video/upload_video_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview UploadVideoWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      UploadVideoWidget(
        routineRef: PreviewDocumentReference(
          data: {
            'title': 'Preview Dance Event',
            'routineName': 'Preview Routine',
            'display_name': 'Preview Routine',
          },
        ),
      ),
    );

    expect(find.byType(UploadVideoWidget), findsOneWidget);
  });
}
