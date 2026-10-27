import 'package:dan_z_i_n_g/diaries/record_notes/record_notes_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview RecordNotesWidget', (tester) async {
    await pumpWidgetPreview(tester, RecordNotesWidget());

    expect(find.byType(RecordNotesWidget), findsOneWidget);
  });
}
