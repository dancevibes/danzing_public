import 'package:dan_z_i_n_g/old_cal/class_checklist/class_checklist_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview ClassChecklistWidget', (tester) async {
    await pumpWidgetPreview(tester, ClassChecklistWidget());

    expect(find.byType(ClassChecklistWidget), findsOneWidget);
  });
}
