import 'package:dan_z_i_n_g/diaries/write_notes/write_notes_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview WriteNotesWidget', (tester) async {
    await pumpWidgetPreview(tester, WriteNotesWidget());

    expect(find.byType(WriteNotesWidget), findsOneWidget);
  });
}
