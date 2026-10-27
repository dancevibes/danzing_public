import 'package:dan_z_i_n_g/calendar/add_event/add_event_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AddEventWidget', (tester) async {
    await pumpWidgetPreview(tester, AddEventWidget());

    expect(find.byType(AddEventWidget), findsOneWidget);
  });
}
