import 'package:dan_z_i_n_g/acct_setup/add_team_admin_page/add_team_admin_page_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'widget_preview_test_support.dart';

void main() {
  testWidgets('Preview AddTeamAdminPageWidget', (tester) async {
    await pumpWidgetPreview(tester, AddTeamAdminPageWidget());

    expect(find.byType(AddTeamAdminPageWidget), findsOneWidget);
  });
}
