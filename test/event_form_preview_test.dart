import 'package:dan_z_i_n_g/calendar/event_form_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview EventFormWidget', (tester) async {
    await pumpWidgetPreview(tester, EventFormWidget());

    expect(find.byType(EventFormWidget), findsOneWidget);
  });
}
