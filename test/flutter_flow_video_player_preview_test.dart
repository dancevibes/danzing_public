import 'package:dan_z_i_n_g/flutter_flow/flutter_flow_video_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview FlutterFlowVideoPlayer', (tester) async {
    await pumpWidgetPreview(
      tester,
      FlutterFlowVideoPlayer(
        path: 'https://example.com/preview.mp4',
        lazyLoad: true,
      ),
    );

    expect(find.byType(FlutterFlowVideoPlayer), findsOneWidget);
  });
}
