import 'package:dan_z_i_n_g/components/danzing_video_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanzingVideoPlayer', (tester) async {
    await pumpWidgetPreview(
      tester,
      DanzingVideoPlayer(
        videoUrl: 'https://example.com/preview.mp3',
        fileRef: PreviewDocumentReference(),
        routineRef: PreviewDocumentReference(),
        title: 'Preview Dance Event',
      ),
    );

    expect(find.byType(DanzingVideoPlayer), findsOneWidget);
  });
}
