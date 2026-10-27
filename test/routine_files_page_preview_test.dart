import 'package:dan_z_i_n_g/files_feature/routine_files_page/routine_files_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RoutineFilesPageWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      RoutineFilesPageWidget(
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
      ),
    );

    expect(find.byType(RoutineFilesPageWidget), findsOneWidget);
  });
}
