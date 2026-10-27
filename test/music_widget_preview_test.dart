import 'package:dan_z_i_n_g/files_feature/music_widget/music_widget_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview MusicWidgetWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      MusicWidgetWidget(
        startMs: 10,
        endMs: 10,
        musicPath: 'https://example.com/preview.mp3',
      ),
    );

    expect(find.byType(MusicWidgetWidget), findsOneWidget);
  });
}
