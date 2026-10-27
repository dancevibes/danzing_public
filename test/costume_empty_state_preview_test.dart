import 'package:dan_z_i_n_g/components/costume_empty_state/costume_empty_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CostumeEmptyStateWidget', (tester) async {
    await pumpWidgetPreview(tester, CostumeEmptyStateWidget());

    expect(find.byType(CostumeEmptyStateWidget), findsOneWidget);
  });
}
