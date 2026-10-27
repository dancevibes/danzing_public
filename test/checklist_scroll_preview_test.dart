import 'package:dan_z_i_n_g/calendar/checklist_scroll/checklist_scroll_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ChecklistScrollWidget', (tester) async {
    await pumpWidgetPreview(tester, ChecklistScrollWidget());

    expect(find.byType(ChecklistScrollWidget), findsOneWidget);
  });
}
