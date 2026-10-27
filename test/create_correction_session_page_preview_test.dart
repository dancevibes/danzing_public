import 'package:dan_z_i_n_g/corrections_feature/create_correction_session_page/create_correction_session_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CreateCorrectionSessionPageWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      CreateCorrectionSessionPageWidget(
        routineRef: PreviewDocumentReference(),
        audioUrl: 'https://example.com/preview.mp3',
      ),
      withRouter: true,
    );

    expect(find.byType(CreateCorrectionSessionPageWidget), findsOneWidget);
  });
}
