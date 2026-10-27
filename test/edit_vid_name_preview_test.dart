import 'package:dan_z_i_n_g/files_feature/edit_vid_name/edit_vid_name_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EditVidNameWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      EditVidNameWidget(
        fileName: 'Preview Dance Event',
        filePath: 'https://example.com/preview.mp3',
        videoUrl: 'https://example.com/preview.mp3',
        filesRef: PreviewDocumentReference(data: {'subFolder': 'Preview'}),
        isClass: false,
      ),
    );

    expect(find.byType(EditVidNameWidget), findsOneWidget);
  });
}
