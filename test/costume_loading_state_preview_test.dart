import 'package:dan_z_i_n_g/components/costume_loading_state/costume_loading_state_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview CostumeLoadingStateWidget', (tester) async {
    await pumpWidgetPreview(tester, CostumeLoadingStateWidget());

    expect(find.byType(CostumeLoadingStateWidget), findsOneWidget);
  });
}
