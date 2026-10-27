import 'package:dan_z_i_n_g/calendar/event_tile/event_tile_widget.dart';
import 'package:dan_z_i_n_g/backend/schema/timeline_events_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EventTileWidget', (tester) async {
    await pumpWidgetPreview(
      tester,
      EventTileWidget(
        title: 'Preview Dance Event',
        start: DateTime(2026, 10, 10, 10),
        end: DateTime(2026, 10, 10, 12),
        eventR: TimelineEventsRecord.getDocumentFromData({
          'title': 'Preview Dance Event',
          'start': DateTime(2026, 10, 10, 10),
          'end': DateTime(2026, 10, 10, 12),
          'location': 'Preview Studio',
        }, PreviewDocumentReference()),
      ),
    );

    expect(find.byType(EventTileWidget), findsOneWidget);
    expect(find.text('Preview Dance Event'), findsOneWidget);
  });
}
