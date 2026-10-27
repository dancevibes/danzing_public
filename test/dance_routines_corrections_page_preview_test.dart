import 'package:dan_z_i_n_g/routines/dance_routines_corrections_page/dance_routines_corrections_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview DanceRoutinesCorrectionsPageWidget', (tester) async {
    await pumpWidgetPreview(tester, DanceRoutinesCorrectionsPageWidget());

    expect(find.byType(DanceRoutinesCorrectionsPageWidget), findsOneWidget);
  });
}
