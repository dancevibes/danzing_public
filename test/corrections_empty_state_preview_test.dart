import 'package:dan_z_i_n_g/components/corrections_empty_state/corrections_empty_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CorrectionsEmptyStateWidget', (tester) async {
    await pumpWidgetPreview(tester, CorrectionsEmptyStateWidget());

    expect(find.byType(CorrectionsEmptyStateWidget), findsOneWidget);
  });
}
