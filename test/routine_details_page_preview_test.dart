import 'package:dan_z_i_n_g/corrections_feature/routine_details_page/routine_details_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RoutineDetailsPageWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      RoutineDetailsPageWidget(
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
      ),
    );

    expect(find.byType(RoutineDetailsPageWidget), findsOneWidget);
  });
}
