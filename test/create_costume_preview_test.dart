import 'package:dan_z_i_n_g/costumes/create_costume/create_costume_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';
import 'package:dan_z_i_n_g/backend/schema/routines_record.dart';

void main() {
  testWidgets('Preview CreateCostumeWidget', (tester) async {
    await initializeWidgetPreviewFirebase();
    final routineReference = previewFirestoreReference(
      'routines',
      'preview-routine',
    );
    await pumpWidgetPreview(
      tester,
      CreateCostumeWidget(
        routineR: RoutinesRecord.getDocumentFromData({
          'title': 'Preview Dance Event',
          'routineName': 'Preview Routine',
          'display_name': 'Preview Routine',
          'start': DateTime(2026, 10, 10, 10),
          'end': DateTime(2026, 10, 10, 12),
          'created_time': DateTime(2026, 10, 1),
          'location': 'Preview Studio',
        }, routineReference),
        routineRef: routineReference,
      ),
    );

    expect(find.byType(CreateCostumeWidget), findsOneWidget);
  });
}
