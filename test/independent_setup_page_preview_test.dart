import 'package:dan_z_i_n_g/acct_setup/independent_setup_page/independent_setup_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview IndependentSetupPageWidget', (tester) async {
    await pumpWidgetPreview(tester, IndependentSetupPageWidget());

    expect(find.byType(IndependentSetupPageWidget), findsOneWidget);
  });
}
