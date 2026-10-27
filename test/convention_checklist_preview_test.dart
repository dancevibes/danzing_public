import 'package:dan_z_i_n_g/old_cal/convention_checklist/convention_checklist_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ConventionChecklistWidget', (tester) async {
    await pumpWidgetPreview(tester, ConventionChecklistWidget());

    expect(find.byType(ConventionChecklistWidget), findsOneWidget);
  });
}
