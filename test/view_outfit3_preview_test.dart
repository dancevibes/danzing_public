import 'package:dan_z_i_n_g/costumes/view_outfit3/view_outfit3_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';
import 'package:dan_z_i_n_g/backend/schema/costumes_record.dart';
import 'package:dan_z_i_n_g/backend/schema/routines_record.dart';

void main() {
  testWidgets('Preview ViewOutfit3Widget', (tester) async {
    await pumpWidgetPreview(
      tester,
      ViewOutfit3Widget(
        costumeR: CostumesRecord.getDocumentFromData({
          'title': 'Preview Dance Event',
          'routineName': 'Preview Routine',
          'display_name': 'Preview Routine',
          'start': DateTime(2026, 10, 10, 10),
          'end': DateTime(2026, 10, 10, 12),
          'created_time': DateTime(2026, 10, 1),
          'location': 'Preview Studio',
        }, PreviewDocumentReference()),
        routineR: RoutinesRecord.getDocumentFromData({
          'title': 'Preview Dance Event',
          'routineName': 'Preview Routine',
          'display_name': 'Preview Routine',
          'start': DateTime(2026, 10, 10, 10),
          'end': DateTime(2026, 10, 10, 12),
          'created_time': DateTime(2026, 10, 1),
          'location': 'Preview Studio',
        }, PreviewDocumentReference()),
      ),
    );

    expect(find.byType(ViewOutfit3Widget), findsOneWidget);
  });
}
