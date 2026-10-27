import 'package:dan_z_i_n_g/diaries/note_picker/note_picker_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview NotePickerWidget', (tester) async {
    await pumpWidgetPreview(tester, NotePickerWidget());

    expect(find.byType(NotePickerWidget), findsOneWidget);
  });
}
