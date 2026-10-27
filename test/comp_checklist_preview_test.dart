import 'package:dan_z_i_n_g/old_cal/comp_checklist/comp_checklist_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CompChecklistWidget', (tester) async {
    await pumpWidgetPreview(tester, CompChecklistWidget());

    expect(find.byType(CompChecklistWidget), findsOneWidget);
  });
}
