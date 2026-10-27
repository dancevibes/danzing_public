import 'package:dan_z_i_n_g/corrections_feature/view_correction_items_page/view_correction_items_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ViewCorrectionItemsPageWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      ViewCorrectionItemsPageWidget(
        sessionRef: previewFirestoreReference(
          'feedback_sessions',
          'preview-session',
        ),
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
        audioUrl: 'https://example.com/preview.mp3',
      ),
    );

    expect(find.byType(ViewCorrectionItemsPageWidget), findsOneWidget);
  });
}
