import 'package:dan_z_i_n_g/custom_code/widgets/play_segment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview PlaySegment', (tester) async {
    await pumpWidgetPreview(
      tester,
      PlaySegment(
        audioUrl: 'https://example.com/preview.mp3',
        startMs: 10,
        endMs: 10,
      ),
    );

    expect(find.byType(PlaySegment), findsOneWidget);
  });
}
