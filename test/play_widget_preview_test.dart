import 'package:dan_z_i_n_g/files_feature/play_widget/play_widget_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview PlayWidgetWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      PlayWidgetWidget(
        startMs: 10,
        endMs: 10,
        audioUrl: 'https://example.com/preview.mp3',
      ),
    );

    expect(find.byType(PlayWidgetWidget), findsOneWidget);
  });
}
