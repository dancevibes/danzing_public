import 'package:dan_z_i_n_g/custom_code/widgets/waveform_annotation_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview WaveformAnnotationPlayer', (tester) async {
    await pumpWidgetPreview(
      tester,
      WaveformAnnotationPlayer(
        audioUrl: 'https://example.com/preview.mp3',
        onSaveAnnotation: (arg0, arg1, arg2) async {},
      ),
    );

    expect(find.byType(WaveformAnnotationPlayer), findsOneWidget);
  });
}
