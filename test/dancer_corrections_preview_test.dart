import 'package:dan_z_i_n_g/parents/dancer_corrections/dancer_corrections_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DancerCorrectionsWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      DancerCorrectionsWidget(
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
      ),
    );

    expect(find.byType(DancerCorrectionsWidget), findsOneWidget);
  });
}
