import 'package:dan_z_i_n_g/files_feature/video_player_page/video_player_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview VideoPlayerPageWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      VideoPlayerPageWidget(
        routineRef: PreviewDocumentReference(),
        videoURL: 'https://example.com/preview.mp3',
        videoName: 'Preview Dance Event',
        fileRef: PreviewDocumentReference(),
      ),
    );

    expect(find.byType(VideoPlayerPageWidget), findsOneWidget);
  });
}
