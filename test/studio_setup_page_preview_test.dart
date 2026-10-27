import 'package:dan_z_i_n_g/acct_setup/studio_setup_page/studio_setup_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview StudioSetupPageWidget', (tester) async {
    await pumpWidgetPreview(tester, StudioSetupPageWidget());

    expect(find.byType(StudioSetupPageWidget), findsOneWidget);
  });
}
