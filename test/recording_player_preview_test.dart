import 'package:dan_z_i_n_g/diaries/recording_player/recording_player_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';
import 'package:dan_z_i_n_g/backend/schema/notes_record.dart';

void main() {
  testWidgets('Preview RecordingPlayerWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      RecordingPlayerWidget(
        noteRef: NotesRecord.getDocumentFromData({
          'title': 'Preview Dance Event',
          'routineName': 'Preview Routine',
          'display_name': 'Preview Routine',
          'createdAt': DateTime(2026, 10, 1),
          'start': DateTime(2026, 10, 10, 10),
          'end': DateTime(2026, 10, 10, 12),
          'created_time': DateTime(2026, 10, 1),
          'location': 'Preview Studio',
        }, PreviewDocumentReference()),
        notesRef: PreviewDocumentReference(),
      ),
    );

    expect(find.byType(RecordingPlayerWidget), findsOneWidget);
  });
}
