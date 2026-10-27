import 'package:dan_z_i_n_g/custom_code/widgets/audio_sync_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AudioSyncWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      AudioSyncWidget(
        audioUrl: 'https://example.com/preview.mp3',
        startMs: 10,
        endMs: 10,
        onSegmentSelected: (arg0, arg1) async {},
      ),
    );

    expect(find.byType(AudioSyncWidget), findsOneWidget);
  });
}
