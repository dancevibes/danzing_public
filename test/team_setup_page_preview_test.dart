import 'package:dan_z_i_n_g/acct_setup/team_setup_page/team_setup_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview TeamSetupPageWidget', (tester) async {
    await pumpWidgetPreview(tester, TeamSetupPageWidget());

    expect(find.byType(TeamSetupPageWidget), findsOneWidget);
  });
}
