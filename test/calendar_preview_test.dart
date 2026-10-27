import 'package:dan_z_i_n_g/calendar/calendar/calendar_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CalendarWidget', (tester) async {
    await pumpWidgetPreview(tester, CalendarWidget());

    expect(find.byType(CalendarWidget), findsOneWidget);
  });
}
