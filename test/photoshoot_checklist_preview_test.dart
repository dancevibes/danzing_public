import 'package:dan_z_i_n_g/old_cal/photoshoot_checklist/photoshoot_checklist_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview PhotoshootChecklistWidget', (tester) async {
    await pumpWidgetPreview(tester, PhotoshootChecklistWidget());

    expect(find.byType(PhotoshootChecklistWidget), findsOneWidget);
  });
}
