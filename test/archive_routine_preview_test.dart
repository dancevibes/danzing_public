import 'package:dan_z_i_n_g/archive_feature/archive_routine/archive_routine_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ArchiveRoutineWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    await pumpWidgetPreview(
      tester,
      ArchiveRoutineWidget(
        routineRef: previewFirestoreReference('routines', 'preview-routine'),
        filesRef: previewFirestoreReference('files', 'preview-file'),
        routineName: 'Preview Dance Event',
      ),
    );

    expect(find.byType(ArchiveRoutineWidget), findsOneWidget);
  });
}
